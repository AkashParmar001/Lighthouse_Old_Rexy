import 'dart:async';
import 'dart:math';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'limits.dart';
import 'overlap_engine.dart';
import 'room_manager.dart';
import 'retention.dart';

int elapsedAt(DateTime deadline) =>
    (roundMs - deadline.difference(DateTime.now().toUtc()).inMilliseconds)
        .clamp(0, roundMs);

/// One engine per database room ID on the single game server. Coalesce
/// simultaneous first connections, including those following a restart.
class RoundRuntime {
  static final _running = <int, Future<RoundRuntime>>{};
  static Future<RoundRuntime> open(Session session, LiveRoom room) async {
    if (!room.started) reject('Round has not started.');
    final pending = _running.putIfAbsent(room.id, () async {
      final row = await RoundRecord.db.findFirstRow(
        session,
        where: (t) => t.roomId.equals(room.id),
      );
      if (row == null ||
          row.foundIds.length == clueCount ||
          elapsedAt(row.deadline) >= roundMs) {
        reject('Round ended.');
      }
      return RoundRuntime._(row, session.serverpod);
    });
    try {
      return await pending;
    } catch (_) {
      if (identical(_running[room.id], pending)) {
        _running.removeWhere((id, value) => id == room.id);
      }
      rethrow;
    }
  }

  RoundRuntime._(this.record, this._pod)
    : engine = OverlapEngine(
        decodeLayout(record.layout),
        discoveries: record.foundIds,
        duration: record.durationMs,
      ),
      _initial = elapsedAt(record.deadline),
      _written = record.foundIds.length {
    _tick = Timer.periodic(const Duration(milliseconds: 50), (_) => _step());
  }
  final Serverpod _pod;
  final RoundRecord record;
  final OverlapEngine engine;
  final _clock = Stopwatch()..start();
  final int _initial;
  final _end = StreamController<void>.broadcast();
  Stream<void> get end => _end.stream;
  late final Timer _tick;
  int _written;
  Future<void>? _writing;
  bool _closing = false;
  int get elapsed =>
      max(_initial + _clock.elapsedMilliseconds, elapsedAt(record.deadline));

  void _step() {
    engine.advance(elapsed);
    if (engine.finished) {
      _tick.cancel();
      unawaited(_finish());
    } else if (_written != engine.found.length && _writing == null) {
      unawaited(
        flush().catchError((Object e) {
          // withSession logs the error. The next tick retries the durable snapshot.
        }),
      );
    }
  }

  Future<void> flush() {
    if (_written == engine.found.length) return Future<void>.value();
    return _writing ??= _save().whenComplete(() => _writing = null);
  }

  Future<void> _save() async {
    while (_written < engine.found.length) {
      final ids = engine.found;
      final duration = engine.duration;
      await _pod.withSession((s) async {
        await s.db.transaction((tx) async {
          final row = await RoundRecord.db.findById(
            s,
            record.id!,
            transaction: tx,
            lockMode: LockMode.forUpdate,
          );
          if (row == null) throw StateError('Missing round');
          if (!ids.toSet().containsAll(row.foundIds)) {
            throw StateError('Conflicting round state');
          }
          // The round row is the checkpoint. Commit discoveries and their
          // qualified participants atomically before publishing the score.
          final seats = await MatchSeat.db.find(
            s,
            where: (t) => t.roundId.equals(row.id!),
            transaction: tx,
          );
          final byTicket = {
            for (final seat in seats) seat.ticketDigest: seat.id!,
          };
          for (final clue in ids.where((id) => !row.foundIds.contains(id))) {
            final credit = engine.earnedBy[clue]!;
            final event = await ClueDiscovery.db.insertRow(
              s,
              ClueDiscovery(
                roundId: row.id!,
                clue: clue,
                elapsedMs: credit.elapsed,
              ),
              transaction: tx,
            );
            await ClueContributor.db.insert(s, [
              for (final ticket in credit.tickets)
                ClueContributor(
                  discoveryId: event.id!,
                  seatId: byTicket[ticket]!,
                ),
            ], transaction: tx);
          }
          row.foundIds = ids;
          row.durationMs = duration;
          await RoundRecord.db.updateRow(s, row, transaction: tx);
          if (ids.length == clueCount) {
            final room = await SavedRoom.db.findById(
              s,
              record.roomId,
              transaction: tx,
              lockMode: LockMode.forUpdate,
            );
            if (room != null) {
              room.expiresAt = DateTime.now().toUtc();
              await SavedRoom.db.updateRow(s, room, transaction: tx);
            }
          }
        });
      }, enableLogging: false);
      _written = ids.length;
    }
  }

  Future<void> _finish() async {
    if (_closing) return;
    _closing = true;
    unawaited(_end.close());
    try {
      for (var attempt = 0; attempt < 6; attempt++) {
        try {
          await flush();
          return;
        } catch (_) {
          await Future<void>.delayed(Duration(milliseconds: 250 << attempt));
        }
      }
    } finally {
      _running.removeWhere((id, value) => id == record.roomId);
    }
  }

  static Future<RoundScore> result(
    Session session,
    String code,
    String key,
  ) async {
    guard(session, Operation.poll, code: code, key: key);
    final hash = digest(key);
    final rows = await RoundRecord.db.find(
      session,
      where: (t) => t.code.equals(code) & (t.deadline > historyCutoff),
    );
    for (final row in rows) {
      if (!row.accessDigests.contains(hash)) continue;
      final active = _running[row.roomId];
      if (active != null) {
        final runtime = await active;
        runtime.engine.advance(runtime.elapsed);
        await runtime.flush();
        return runtime.engine.frame().score;
      }
      return scoreFor(row.foundIds, elapsedAt(row.deadline), row.durationMs);
    }
    reject('Round unavailable.');
  }
}

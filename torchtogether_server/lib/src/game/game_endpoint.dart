import 'activity.dart';
import 'dart:async';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'room_manager.dart';
import 'limits.dart';
import 'round_runtime.dart';
import 'stream_guard.dart';

class GameEndpoint extends Endpoint {
  static final _streams = StreamGuard();

  /// Explicit takeover for a lost connection. The ticket never changes
  /// and nickname alone is not accepted as proof of ownership.
  Future<JoinTicket> resumePlayer(
    Session session,
    String code,
    String playerKey,
  ) async {
    final (room, player) = await accessRoom(
      session,
      code,
      (m) => m.sender(code, playerKey),
      operation: Operation.resume,
      key: playerKey,
    );
    final runtime = await RoundRuntime.open(session, room);
    final id = digest(playerKey);
    runtime.engine.advance(runtime.elapsed);
    if (runtime.engine.finished) reject('Round ended.');
    _streams.replace(id);
    runtime.engine.disconnect(id, runtime.elapsed);
    return JoinTicket(
      roomCode: code,
      playerKey: playerKey,
      color: player.color,
    );
  }

  Future<void> sendPlayerTorch(
    Session session,
    String code,
    String playerKey,
    Stream<TorchState> input,
  ) async {
    final (room, candidate) = await accessRoom(
      session,
      code,
      (m) => m.sender(code, playerKey),
      operation: Operation.stream,
      key: playerKey,
    );
    final runtime = await RoundRuntime.open(session, room);
    final id = digest(playerKey);
    final lease = _streams.connect(id, candidate, room.expiresAt);
    final player = lease.player;
    int? connection;
    var reason = 'disconnected';
    try {
      connection = await openConnection(session, runtime.record.id!, id);
      if (!lease.active || runtime.engine.finished) return;
      await for (final event in untilEnd(
        input,
        room.expiresAt,
        stopped: runtime.end,
        replaced: lease.replaced,
      )) {
        if (!lease.active || runtime.engine.finished) break;
        player.checkInput(event);
        final state = player.accept(event);
        if (!event.x.isFinite ||
            !event.y.isFinite ||
            event.x < 0 ||
            event.y < 0 ||
            event.x > 1 ||
            event.y > 1) {
          unawaited(audit(session, 'stream', 'invalid_position'));
          runtime.engine.disconnect(id, runtime.elapsed);
          continue;
        } else if (state != null) {
          runtime.engine.move(id, state, runtime.elapsed);
        } else {
          runtime.engine.observeSuppressed(id, event, runtime.elapsed);
        }
        if (state != null && !runtime.engine.finished) {
          await session.messages.postMessage(room.channel, state);
        }
      }
    } on RoomException {
      reason = 'rejected';
      await audit(session, 'stream', 'rejected');
      rethrow;
    } finally {
      if (!lease.active) reason = 'replaced';
      if (runtime.engine.finished) reason = 'finished';
      if (_streams.release(id, lease)) {
        runtime.engine.disconnect(id, runtime.elapsed);
      }
      if (connection != null) {
        await closeConnection(session, connection, reason);
      }
    }
  }

  Stream<TorchState> watchRoomTorches(
    Session session,
    String code,
    String hostKey,
  ) async* {
    final room = await accessRoom(
      session,
      code,
      (m) => m.host(code, hostKey),
      operation: Operation.stream,
      key: hostKey,
    );
    final runtime = await RoundRuntime.open(session, room);
    _streams.watch(room.channel);
    try {
      yield* untilEnd(
        session.messages.createStream<TorchState>(room.channel),
        room.expiresAt,
        stopped: runtime.end,
      );
    } finally {
      _streams.unwatch(room.channel);
    }
  }

  /// Team score only. Does not expose any clue locations.
  Future<RoundScore> result(Session session, String code, String key) =>
      RoundRuntime.result(session, code, key);

  Stream<HostFrame> hostFrames(
    Session session,
    String code,
    String hostKey,
  ) async* {
    final room = await accessRoom(
      session,
      code,
      (m) => m.host(code, hostKey),
      operation: Operation.stream,
      key: hostKey,
    );
    final runtime = await RoundRuntime.open(session, room);
    _streams.watch(room.channel);
    try {
      while (true) {
        runtime.engine.advance(runtime.elapsed);
        final frame = runtime.engine.frame();
        await runtime.flush();
        yield frame;
        if (frame.score.finished) return;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    } finally {
      _streams.unwatch(room.channel);
    }
  }
}

import 'activity.dart';
import 'dart:math';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

import 'limits.dart';
import 'player_store.dart';
import 'overlap_engine.dart';

String digest(String key) => sha256.convert(utf8.encode(key)).toString();

Future<HostTicket> createRoom(Session session) async {
  guard(session, Operation.create);
  return session.db.transaction((tx) async {
    // One transaction-scoped lock across all workers. Only creation needs
    // global serialization; joins and starts lock a single room instead.
    await session.db.unsafeQuery(
      'SELECT 1 FROM pg_advisory_xact_lock(843211, 1)',
      transaction: tx,
      timeoutInSeconds: 5,
    );
    final now = DateTime.now().toUtc();
    await SavedRoom.db.deleteWhere(
      session,
      where: (t) => t.expiresAt <= now,
      transaction: tx,
    );
    if (await SavedRoom.db.count(session, transaction: tx) >= 256) {
      reject('Room limit reached.');
    }
    final manager = RoomManager();
    for (var attempt = 0; attempt < 5; attempt++) {
      final ticket = manager.create();
      final existing = await SavedRoom.db.findFirstRow(
        session,
        where: (t) => t.code.equals(ticket.roomCode),
        transaction: tx,
      );
      if (existing != null) continue;
      final room = manager._get(ticket.roomCode);
      await SavedRoom.db.insertRow(
        session,
        SavedRoom(
          code: ticket.roomCode,
          hostDigest: room.hostKey,
          members: '[]',
          started: false,
          expiresAt: room.expiresAt,
        ),
        transaction: tx,
      );
      return ticket;
    }
    reject('Could not reserve a room. Please retry.');
  });
}

/// Serialize joins and starts on one row so a concurrent join cannot overwrite another.
Future<T> accessRoom<T>(
  Session session,
  String code,
  T Function(RoomManager) action, {
  required Operation operation,
  String? key,
}) async {
  guard(session, operation, code: code, key: key);
  final write = operation == Operation.join || operation == Operation.start;
  Future<T> load(Transaction? tx) async {
    final row = await SavedRoom.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code),
      transaction: tx,
      lockMode: write ? LockMode.forUpdate : null,
    );
    if (row == null || !row.expiresAt.isAfter(DateTime.now().toUtc())) {
      reject('Room unavailable.');
    }
    final room = LiveRoom(row.hostDigest, 'torch_${row.id}', id: row.id!)
      ..started = row.started
      ..expiresAt = row.expiresAt;
    final seats = await RoomMember.db.find(
      session,
      where: (t) => t.roomId.equals(row.id!),
      orderBy: (t) => t.id,
      transaction: tx,
    );
    for (final seat in seats) {
      room.players[seat.ticketDigest] = Player(seat.nickname, seat.color);
    }
    final manager = RoomManager();
    manager._rooms[code] = room;
    final result = action(manager);
    if (write) {
      if (operation == Operation.join) {
        final ticket = result as JoinTicket;
        await saveMember(
          session,
          tx!,
          row.id!,
          ticket,
          room.players[digest(ticket.playerKey)]!.name,
          key,
        );
        return result;
      }
      row.started = room.started;
      row.expiresAt = room.expiresAt;
      if (operation == Operation.start) {
        final match = await RoundRecord.db.insertRow(
          session,
          RoundRecord(
            roomId: row.id!,
            code: code,
            accessDigests: [row.hostDigest, ...room.players.keys],
            deadline: room.expiresAt,
            layout: encodeLayout(makeLayout(Random.secure())),
            foundIds: [],
            durationMs: roundMs,
          ),
          transaction: tx,
        );
        await MatchSeat.db.insert(session, [
          for (final seat in seats)
            MatchSeat(
              roundId: match.id!,
              playerId: seat.playerId,
              ticketDigest: seat.ticketDigest,
            ),
        ], transaction: tx);
      }
      await SavedRoom.db.updateRow(session, row, transaction: tx);
    }
    return result;
  }

  try {
    return await (write
        ? session.db.transaction<T>((tx) => load(tx))
        : load(null));
  } on RoomException catch (e) {
    if (e.message.startsWith('Invalid') || e.message == 'Torch unavailable.') {
      await audit(session, operation.name, 'access_denied');
    }
    rethrow;
  }
}

Never reject(String message) => throw RoomException(message: message);

String validateNickname(String nickname) {
  if (nickname.length > 64) reject('Invalid nickname.');
  final name = nickname.trim();
  if (name.isEmpty ||
      name.length > 24 ||
      RegExp(
        r'[\x00-\x1f\x7f-\x9f\u200b\u2028-\u202e\u2066-\u2069]',
      ).hasMatch(nickname)) {
    reject('Invalid nickname.');
  }
  return name;
}

class Player {
  Player(this.name, this.color);
  final String name;
  final String color;
  final clock = Stopwatch()..start();
  int nextUpdate = 0;
  bool connected = false;

  int _second = -1;
  int _received = 0;
  void checkInput(TorchState input) {
    if (input.color.length > 32) reject('Invalid torch input.');
    if (clock.elapsed.inSeconds != _second) {
      _second = clock.elapsed.inSeconds;
      _received = 0;
    }
    if (++_received > 120) reject('Too many torch updates.');
  }

  TorchState? accept(TorchState input, {int? elapsedMs}) {
    final now = elapsedMs ?? clock.elapsedMilliseconds;
    if (now < nextUpdate || !input.x.isFinite || !input.y.isFinite) return null;
    nextUpdate = now + 50;
    return TorchState(
      color: color,
      x: input.x.clamp(0.0, 1.0),
      y: input.y.clamp(0.0, 1.0),
    );
  }
}

class LiveRoom {
  LiveRoom(this.hostKey, this.channel, {this.id = 0});
  final int id;
  final String hostKey;
  final players = <String, Player>{};

  DateTime expiresAt = DateTime.now().toUtc().add(const Duration(minutes: 15));
  bool started = false;
  final String channel;
}

class RoomManager {
  final _random = Random.secure();
  final _rooms = <String, LiveRoom>{};
  static const _colors = [
    '#FFB74D',
    '#4FC3F7',
    '#F06292',
    '#81C784',
    '#BA68C8',
    '#FFF176',
    '#4DB6AC',
    '#FF8A65',
    '#7986CB',
    '#AED581',
    '#E57373',
    '#90A4AE',
  ];
  String _key() => List.generate(
    24,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  HostTicket create() {
    if (_rooms.length >= 256) reject('Room limit reached.');
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String code;
    do {
      code = List.generate(
        6,
        (_) => alphabet[_random.nextInt(alphabet.length)],
      ).join();
    } while (_rooms.containsKey(code));
    final key = _key();
    _rooms[code] = LiveRoom(digest(key), _key());

    return HostTicket(roomCode: code, hostKey: key);
  }

  int status(String code, String key) {
    final room = _get(code);
    final hash = digest(key);
    if (hash != room.hostKey && !room.players.containsKey(hash)) {
      reject('Invalid key.');
    }
    if (!room.started) return 0;
    return (room.expiresAt.difference(DateTime.now().toUtc()).inMilliseconds /
            1000)
        .ceil()
        .clamp(1, 90);
  }

  LiveRoom _get(String code) => _rooms[code] ?? reject('Room unavailable.');

  LiveRoom host(String code, String key) {
    final room = _get(code);
    if (digest(key) != room.hostKey) reject('Invalid host key.');
    return room;
  }

  JoinTicket join(String code, String nickname) {
    final room = _get(code);
    if (room.started || room.players.length >= _colors.length) {
      reject('Room closed or full.');
    }
    final name = validateNickname(nickname);
    if (room.players.values.any(
      (p) => p.name.toLowerCase() == name.toLowerCase(),
    )) {
      reject('Nickname taken.');
    }
    final key = _key();
    final player = room.players[digest(key)] = Player(
      name,
      _colors[room.players.length],
    );
    return JoinTicket(roomCode: code, playerKey: key, color: player.color);
  }

  void start(String code, String key) {
    final room = host(code, key);
    if (room.started || room.players.length < 2) {
      reject('Start requires a lobby with at least two players.');
    }
    room.started = true;

    room.expiresAt = DateTime.now().toUtc().add(
      const Duration(milliseconds: roundMs),
    );
  }

  (LiveRoom, Player) sender(String code, String key) {
    final room = _get(code);
    final player = room.players[digest(key)];
    if (player == null || !room.started || player.connected) {
      reject('Torch unavailable.');
    }
    return (room, player);
  }
}

import 'dart:async';
import 'package:torchtogether_client/torchtogether_client.dart';

/// Exercises the real local API using three independent connections.
Future<void> main() async {
  final clients = List.generate(
    3,
    (_) => Client(
      const String.fromEnvironment(
        'API',
        defaultValue: 'http://localhost:8080/',
      ),
    ),
  );
  final host = clients.first;
  try {
    final room = await host.room.create();
    final code = room.roomCode;
    final players = [
      await clients[1].room.join(code, 'Amber'),
      await clients[2].room.join(code, 'Blue'),
    ];
    try {
      await clients[1].room.start(code, players.first.playerKey);
      throw StateError('Player started the round');
    } on RoomException {
      // Only the host can start.
    }
    final roster = await host.room.roster(code, room.hostKey);
    if (roster.join(',') != 'Amber,Blue') throw StateError('Wrong roster');
    await host.room.start(code, room.hostKey);
    final colors = <String>{};
    final received = host.game
        .watchRoomTorches(code, room.hostKey)
        .firstWhere((event) {
          if (event.x != 1 || event.y != 0)
            throw StateError('Invalid position');
          colors.add(event.color);
          return colors.length == 2;
        })
        .timeout(const Duration(seconds: 10));
    await Future.wait<void>([
      received.then<void>((_) {}),
      for (var i = 0; i < 2; i++)
        clients[i + 1].game.sendPlayerTorch(
          code,
          players[i].playerKey,
          Stream.periodic(
            const Duration(milliseconds: 100),
            (_) => TorchState(color: '#000000', x: 2, y: -1),
          ).take(20),
        ),
    ]);
    if (!players.every((p) => colors.contains(p.color))) {
      throw StateError('Server did not enforce player colors');
    }
    print(
      'PASS: roster, host authorization, two live torches, positions and colors',
    );
  } finally {
    for (final client in clients) {
      client.close();
    }
  }
}

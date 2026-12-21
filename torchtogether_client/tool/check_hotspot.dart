import 'dart:io';
import 'dart:convert';

import 'package:torchtogether_client/torchtogether_client.dart';

Future<void> main(List<String> args) async {
  final url = args.single;
  final clients = List.generate(6, (_) => Client(url));
  final http = HttpClient();
  try {
    final host = clients.first;
    final room = await host.room.create();
    final code = room.roomCode;
    Future<void> check(int? expected) async {
      final request = await http.getUrl(Uri.parse('${url}lan/rooms'));
      final text = await utf8.decoder.bind(await request.close()).join();
      final entries = (jsonDecode(text) as List).where(
        (e) => e['code'] == code,
      );
      if (expected == null
          ? entries.isNotEmpty
          : entries.isEmpty ||
                entries.single['count'] != expected ||
                entries.single.length != 2)
        throw StateError('Invalid listing, expected $expected: $text');
      print('Verified listing: ${expected ?? "closed"}');
    }

    await host.room.roster(code, room.hostKey);
    await check(0);
    final players = await Future.wait([
      for (int i = 1; i <= 5; i++) clients[i].room.join(code, 'Test $i'),
    ]);
    await host.room.roster(code, room.hostKey);
    await check(5);
    await host.room.start(code, room.hostKey);
    await check(null);
    final frame = host.game
        .hostFrames(code, room.hostKey)
        .firstWhere((f) => f.torches.map((t) => t.color).toSet().length == 5)
        .timeout(Duration(seconds: 10));
    await Future.wait([
      for (int i = 0; i < 5; i++)
        clients[i + 1].game.sendPlayerTorch(
          code,
          players[i].playerKey,
          Stream.periodic(
            Duration(milliseconds: 67),
            (_) => TorchState(x: (i + 1) / 6, y: 0.5, color: players[i].color),
          ).take(32),
        ),
    ]);
    print(
      'Received ${(await frame).torches.length} distinct lights on the host.',
    );
  } finally {
    http.close();
    for (final c in clients) {
      c.close();
    }
  }
}

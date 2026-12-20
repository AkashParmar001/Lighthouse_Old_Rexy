// Isolated Ubuntu test only. PGHOST must be the local runner socket.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:torchtogether_client/torchtogether_client.dart';

const url = 'http://127.0.0.1:28080/';
void check(bool ok) {
  if (!ok) throw StateError('Restart invariant failed');
}

Future<void> main() async {
  check(Platform.environment['PGHOST']?.startsWith('/') == true);
  final host = Client(url);
  final h = await host.room.create();
  final code = h.roomCode;
  check(RegExp(r'^[A-Z2-9]{6}$').hasMatch(code));
  final seats = [
    for (final name in ['Alpha', 'Beta']) await host.room.join(code, name),
  ];
  await host.room.start(code, h.hostKey);
  final result = await Process.run('psql', [
    '-XAtw',
    '-c',
    "select layout from torch_round where code='$code' order by id desc limit 1",
  ]);
  check(result.exitCode == 0);
  final layout = jsonDecode(result.stdout as String) as List;
  Future<void> play(int i) async {
    final phones = [Client(url), Client(url)];
    final inputs = [
      StreamController<TorchState>(),
      StreamController<TorchState>(),
    ];
    final uploads = <Future<void>>[];
    for (var n = 0; n < 2; n++) {
      final ticket = seats[n];
      if (i > 0) await phones[n].game.resumePlayer(code, ticket.playerKey);
      uploads.add(
        phones[n].game.sendPlayerTorch(
          code,
          ticket.playerKey,
          inputs[n].stream,
        ),
      );
      inputs[n].add(
        TorchState(x: layout[i][0], y: layout[i][1], color: ticket.color),
      );
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    for (final input in inputs) {
      await input.close();
    }
    await Future.wait(uploads).timeout(const Duration(seconds: 5));
    for (final phone in phones) {
      phone.close();
    }
  }

  await play(0);
  check((await host.game.result(code, h.hostKey)).points == 100);
  host.close();
  print('Restart isolated server then press Enter');
  stdin.readLineSync();
  final next = Client(url);
  final frame = await next.game.hostFrames(code, h.hostKey).first;
  check(
    frame.score.points == 100 &&
        frame.timeLeftMs < 88000 &&
        frame.torches.isEmpty,
  );
  await play(1);
  check((await next.game.result(code, h.hostKey)).points == 200);
  next.close();
  print('PASS: deadline, confirmed score, cleared presence and fresh credit');
}

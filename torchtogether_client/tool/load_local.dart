import 'dart:async';
import 'dart:convert';
import 'package:torchtogether_client/torchtogether_client.dart';

// Deliberately loopback-only. Use an isolated server with fresh credentials.
const api = 'http://127.0.0.1:18080/';
const ticks = 450;
const phones = 12;
final clock = Stopwatch()..start();
Client connect() => Client(api);
void require(bool ok, String reason) {
  if (!ok) throw StateError(reason);
}

class Phone {
  Phone(this.client, this.ticket);
  Client client;
  final JoinTicket ticket;
  late StreamController<TorchState> input;
  late Future<void> upload;
  Object? failure;
  final sent = <int, int>{};
  final received = <int>{};
  void start() {
    input = StreamController<TorchState>();
    upload = client.game
        .sendPlayerTorch(ticket.roomCode, ticket.playerKey, input.stream)
        .catchError((Object e) {
          failure = e;
        });
  }

  Future<void> recover() async {
    // A new connection presents the saved ticket while the old socket
    // still appears alive. Verify the old sender is retired.
    final next = connect();
    final recovered = await next.game.resumePlayer(
      ticket.roomCode,
      ticket.playerKey,
    );
    require(
      recovered.color == ticket.color &&
          recovered.playerKey == ticket.playerKey,
      'Changed identity',
    );
    await upload.timeout(const Duration(seconds: 4));
    unawaited(input.close());
    client.close();
    client = next;
    start();
  }
}

Future<void> room(int index, List<int> latency) async {
  final host = connect();
  final players = <Phone>[];
  StreamSubscription<TorchState>? watch;
  StreamSubscription<HostFrame>? frames;
  int frameCount = 0;
  bool full = false, missing = false, restored = false, empty = false;
  Object? error;
  try {
    final h = await host.room.create();
    for (var n = 0; n < phones; n++) {
      final c = connect();
      players.add(Phone(c, await c.room.join(h.roomCode, 'Lamp$n')));
    }
    await host.room.start(h.roomCode, h.hostKey);
    final colors = {for (final p in players) p.ticket.color: p};
    require(colors.length == phones, 'Missing seats');
    frames = host.game
        .hostFrames(h.roomCode, h.hostKey)
        .listen(
          (frame) {
            frameCount++;
            final active = frame.torches.map((p) => p.color).toSet();
            if (active.length != frame.torches.length ||
                !colors.keys.toSet().containsAll(active) ||
                frame.visibleClues.isNotEmpty ||
                frame.score.points != 0) {
              error = 'Invalid host frame';
            }
            if (active.length == phones) {
              full = true;
              if (missing) restored = true;
            }
            if (full &&
                active.length == phones - 1 &&
                !active.contains(players.first.ticket.color)) {
              missing = true;
            }
            if (restored && active.isEmpty) empty = true;
          },
          onError: (Object e) {
            error = e;
          },
        );
    watch = host.game
        .watchRoomTorches(h.roomCode, h.hostKey)
        .listen(
          (t) {
            final player = colors[t.color];
            final sequence = (t.x * 1000).round();
            final sent = player?.sent[sequence];
            if (player == null ||
                sent == null ||
                t.y != index / 1000 ||
                !player.received.add(sequence)) {
              error = 'Wrong room, unknown player or duplicate delivery';
              return;
            }
            latency.add(clock.elapsedMicroseconds - sent);
          },
          onError: (Object e) {
            error = e;
          },
        );
    for (final p in players) {
      p.start();
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    Future<void>? takeover;
    final polls = <Future<void>>[];
    for (var i = 0; i < ticks; i++) {
      if (i == ticks ~/ 2) takeover = players.first.recover();
      for (final p in players) {
        if (i >= ticks ~/ 2 && i < ticks ~/ 2 + 15 && p == players.first)
          continue;
        if (i == ticks ~/ 2 + 15 && p == players.first) await takeover;
        p.sent[i] = clock.elapsedMicroseconds;
        p.input.add(
          TorchState(x: i / 1000, y: index / 1000, color: p.ticket.color),
        );
        if (i % 15 == 0) {
          polls.add(
            p.client.room
                .status(h.roomCode, p.ticket.playerKey)
                .then<void>((n) {
                  if (n <= 0) error = 'Round ended early';
                })
                .catchError((Object e) {
                  error = e;
                }),
          );
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 67));
    }
    await Future.wait(polls);
    await Future.wait(
      players.map((p) async {
        await p.input.close();
        await p.upload;
      }),
    ).timeout(const Duration(seconds: 6));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    require(error == null, 'Receiver or poll failed: $error');
    require(
      full && missing && restored && empty,
      'Host did not observe disconnect, recovery and cleanup',
    );
    final result = await host.game.result(h.roomCode, h.hostKey);
    require(result.points == 0, 'Top-edge lights earned points');
    for (final p in players) {
      require(p.failure == null, 'Unexpected upload failure: ${p.failure}');
      require(
        p.received.length >= p.sent.length * .95,
        'Less than 95% delivered to a player',
      );
      require(p.received.any((i) => i > ticks - 20), 'Player did not recover');
    }
    print(
      jsonEncode({
        'room': index,
        'attempted': players.fold<int>(0, (s, p) => s + p.sent.length),
        'delivered': players.fold<int>(0, (s, p) => s + p.received.length),
        'polls': polls.length,
        'recovered': true,
        'hostFrames': frameCount,
      }),
    );
  } finally {
    await frames?.cancel();
    await watch?.cancel();
    for (final p in players) {
      p.client.close();
    }
    host.close();
  }
}

Future<void> main() async {
  final times = <int>[];
  await Future.wait([
    for (var i = 0; i < 3; i++) room(i, times),
  ]).timeout(const Duration(seconds: 80));
  times.sort();
  double pct(double p) => times[(p * times.length).ceil() - 1] / 1000;
  print(
    jsonEncode({
      'samples': times.length,
      'p50ms': pct(.50),
      'p95ms': pct(.95),
      'p99ms': pct(.99),
      'maxMs': times.last / 1000,
    }),
  );
}

import 'dart:async';
import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/limits.dart';
import 'package:torchtogether_server/src/game/room_manager.dart';
import 'package:torchtogether_server/src/game/stream_guard.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';

void main() {
  final denied = throwsA(isA<RoomException>());
  final input = TorchState(color: '#000000', x: 0.2, y: 0.3);
  test('operation windows are independent, bounded and recover', () {
    final limits = RequestLimits(maxPeers: 2);
    void create(String id, int ms) =>
        limits.check(Operation.create, id, milliseconds: ms);
    for (var i = 0; i < 12; i++) {
      create('one', 0);
    }
    expect(() => create('one', 59999), denied);
    limits.check(Operation.poll, 'one', milliseconds: 100);
    create('two', 100);
    expect(() => create('three', 101), denied);
    create('three', 60000);
    create('one', 60000);
  });
  test('reject invisible and multiline names and bound untrimmed input', () {
    for (final name in ['\u200b', '\u202etest', 'name\n', ' ' * 80 + 'hi']) {
      expect(() => validateNickname(name), denied);
    }
    expect(validateNickname('  Mira  '), 'Mira');
  });
  test('sender slot and update budget survive rapid reconnect', () {
    final streams = StreamGuard();
    final end = DateTime.now().toUtc().add(const Duration(seconds: 1));
    Player acquire() => streams.acquire('ticket', Player('A', '#112233'), end);
    final sender = acquire();
    expect(acquire, denied);
    expect(sender.accept(input, elapsedMs: 100), isNotNull);
    sender.connected = false;
    expect(acquire().accept(input, elapsedMs: 110), isNull);
    expect(() => streams.acquire('old', sender, DateTime.utc(2000)), denied);
  });
  test('oversize input and excessive sender traffic are rejected', () {
    final p = Player('A', '#123456');
    expect(() => p.checkInput(TorchState(color: 'a' * 33, x: 0, y: 0)), denied);
    for (var i = 0; i < 120; i++) {
      p.checkInput(input);
    }
    expect(() => p.checkInput(input), denied);
  });
  test('host subscriptions bounded per room and released', () {
    final streams = StreamGuard();
    for (var i = 0; i < 3; i++) {
      streams.watch('a');
    }
    expect(() => streams.watch('a'), denied);
    streams.watch('b');
    streams.unwatch('a');
    streams.watch('a');
  });
  test('idle stream ends at deadline and releases source', () async {
    final source = StreamController<TorchState>();
    await untilEnd(
      source.stream,
      DateTime.now().toUtc().add(const Duration(milliseconds: 50)),
    ).drain<void>().timeout(const Duration(seconds: 2));
    expect(source.hasListener, isFalse);
    await source.close();
  });
  test('consumer cancellation releases source and long timer', () async {
    final source = StreamController<TorchState>();
    final sub = untilEnd(
      source.stream,
      DateTime.now().toUtc().add(const Duration(seconds: 90)),
    ).listen((_) {});
    expect(source.hasListener, isTrue);
    await sub.cancel();
    expect(source.hasListener, isFalse);
    await source.close();
  });
  test('expired stream never subscribes to input', () async {
    final source = StreamController<TorchState>();
    await untilEnd(source.stream, DateTime.utc(2000)).drain<void>();
    expect(source.hasListener, isFalse);
  });
}

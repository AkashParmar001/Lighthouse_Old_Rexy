import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/room_manager.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';

void main() {
  final denied = throwsA(isA<RoomException>());
  late RoomManager manager;
  late HostTicket host;
  late String code;
  setUp(() {
    manager = RoomManager();
    host = manager.create();
    code = host.roomCode;
  });
  test('host authority and minimum two players', () {
    final a = manager.join(code, 'A');
    expect(() => manager.start(code, host.hostKey), denied);
    expect(() => manager.sender(code, a.playerKey), denied);
    final b = manager.join(code, 'B');
    expect(b.color, isNot(a.color));
    expect(() => manager.start(code, a.playerKey), denied);
    manager.start(code, host.hostKey);
    expect(() => manager.start(code, host.hostKey), denied);
    expect(() => manager.join(code, 'C'), denied);
    expect(() => manager.sender(code, host.hostKey), denied);
    final (_, player) = manager.sender(code, a.playerKey);
    player.connected = true;
    expect(() => manager.sender(code, a.playerKey), denied);
  });
  test('reject invalid names and cap rooms at 12 players', () {
    for (final name in [' ', 'a' * 25, 'a\nb']) {
      expect(() => manager.join(code, name), denied);
    }
    for (var i = 0; i < 12; i++) {
      manager.join(code, 'p$i');
    }
    expect(() => manager.join(code, 'extra'), denied);
  });
  test('room isolation and duplicate names', () {
    manager.join(code, 'bob');
    expect(() => manager.join(code, ' Bob '), denied);
    expect(() => manager.host(code, manager.create().hostKey), denied);
    expect(() => manager.join('TEST', 'bob'), denied);
  });
  test('clamp, reject nonfinite, enforce color and 50ms interval', () {
    final p = Player('Alice', '#FFFFFF');
    final t = TorchState(color: 'fake', x: -2, y: 3);
    expect(
      p.accept(TorchState(color: '', x: double.nan, y: 0), elapsedMs: 0),
      isNull,
    );
    final accepted = p.accept(t, elapsedMs: 0)!;
    expect([accepted.x, accepted.y, accepted.color], [0, 1, p.color]);
    expect(p.accept(t, elapsedMs: 49), isNull);
    expect(p.accept(t, elapsedMs: 50), isNotNull);
  });
}

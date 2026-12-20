import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/overlap_engine.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';

void main() {
  test('late arrivals and disconnected lights earn no credit', () {
    final engine = OverlapEngine([
      (x: 0.0, y: 0.0),
      for (var i = 1; i < 5; i++) (x: 1.0, y: 1.0),
    ]);
    final light = TorchState(x: 0, y: 0, color: 'red');
    engine.move('gone', light, 0);
    engine.move('a', light, 0);
    engine.disconnect('gone', 200);
    engine.move('b', light, 300);
    engine.move('late', light, 999);
    engine.advance(2500);
    expect(engine.earnedBy[0]!.tickets, ['a', 'b']);
    expect(engine.earnedBy[0]!.elapsed, 1300);
  });
}

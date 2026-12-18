import 'dart:math';
import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/overlap_engine.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';

void main() {
  final spots = makeLayout(Random(12));
  TorchState at(int i) =>
      TorchState(x: spots[i].x, y: spots[i].y, color: '#FFFFFF');
  late OverlapEngine game;
  setUp(() => game = OverlapEngine(spots));
  test('layouts are spaced, in bounds, and survive private storage', () {
    for (var seed = 0; seed < 100; seed++) {
      final layout = makeLayout(Random(seed));
      expect(decodeLayout(encodeLayout(layout)), layout);
      for (final a in layout) {
        expect(a.x, inInclusiveRange(0, 1));
        expect(a.y, inInclusiveRange(0, 1));
        for (final b in layout.where((b) => b != a)) {
          expect(distanceSquared(a, b), greaterThan(4 * radius * radius));
        }
      }
    }
  });
  test(
    'hidden by default, glimmer only on contact, ticket cannot pair with itself',
    () {
      expect(game.frame().visibleClues, isEmpty);
      game.move('a', at(0), 0);
      game.move('a', at(0), 1001);
      expect(game.frame().visibleClues.single.state, 'glimmer');
      expect(game.frame().score.points, 0);
      game.disconnect('a', 1002);
      expect(game.frame().visibleClues, isEmpty);
    },
  );
  test('16:9 geometry and non-finite inputs', () {
    game.move('a', at(0)..x += .08, 0);
    expect(game.frame().visibleClues, isEmpty);
    game.move('a', at(0)..y += .08, 1);
    expect(game.frame().visibleClues, hasLength(1));
    game.move('a', at(0)..x = double.nan, 2);
    expect(game.frame().visibleClues, isEmpty);
  });
  test('replacing a player cannot inherit a hold', () {
    game.move('a', at(0), 0);
    game.move('b', at(0), 0);
    game.move('c', at(0), 500);
    game.disconnect('b', 600);
    game.advance(1499);
    expect(game.found, isEmpty);
    game.advance(1500);
    expect(game.found, [0]);
    game.disconnect('a', 1501);
    game.disconnect('c', 1501);
    expect(game.frame().visibleClues.single.state, 'found');
  });
  test('leaving for even one accepted update resets the clock', () {
    game.move('a', at(0), 0);
    game.move('b', at(0), 0);
    game.move('b', at(1), 999);
    game.move('b', at(0), 1000);
    game.advance(1999);
    expect(game.found, isEmpty);
    game.advance(2000);
    expect(game.found, [0]);
  });
  test('exact deadline counts and late packets cannot extend the clock', () {
    for (final delta in [0, 1]) {
      final g = OverlapEngine(spots);
      g.move('a', at(0), 89000);
      g.move('b', at(0), 89000 + delta);
      g.advance(91000);
      expect(g.frame().score.points, delta == 0 ? 100 : 0);
      expect(g.frame().score.finished, isTrue);
      expect(g.frame().timeLeftMs, 0);
      g.move('b', at(0), 90001);
      g.advance(95000);
      expect(g.frame().score.points, delta == 0 ? 100 : 0);
    }
  });
  test('full clear scores once and duration freezes at last hold', () {
    for (var i = 0; i < 5; i++) {
      game.move('a', at(i), i * 1500);
      game.move('b', at(i), i * 1500);
      game.advance(i * 1500 + 1001);
    }
    game.advance(99999);
    expect(game.frame().score.points, 500);
    expect(game.frame().score.durationMs, 7000);
    expect(game.frame().score.won, isTrue);
    expect(game.frame().visibleClues, hasLength(5));
  });
  test('replayed, unknown, and repeated IDs cannot inflate results', () {
    expect(scoreFor([0, 0, 3, 3, 5, -1], 90000, 90000).points, 200);
    final restored = OverlapEngine(spots, discoveries: [0, 0, 3]);
    restored.move('a', at(3), 100);
    restored.move('b', at(3), 100);
    restored.advance(2000);
    expect(restored.frame().score.points, 200);
  });

  test('rate-limited updates break holds but cannot reveal a new clue', () {
    game.move('a', at(0), 0);
    game.move('b', at(0), 0);
    game.observeSuppressed('b', at(1), 980);
    game.advance(1000);
    expect(game.found, isEmpty);
    expect(game.frame().visibleClues.single.clueId, 0);
    game.move('b', at(0), 1030);
    game.advance(2029);
    expect(game.found, isEmpty);
    game.advance(2030);
    expect(game.found, [0]);
  });
}

import 'dart:convert';
import 'dart:math';
import '../generated/protocol.dart';

const roundMs = 90000;
const clueCount = 5;
const pointsPerClue = 100;
const holdMs = 1000;
const radius = 0.12;
typedef Spot = ({double x, double y});

double distanceSquared(Spot a, Spot b) {
  final dx = (a.x - b.x) * 16 / 9;
  final dy = a.y - b.y;
  return dx * dx + dy * dy;
}

/// Randomly jitter a subset of well-spaced cells. No rejection loop and no
/// two clue circles intersect, even at the extreme offsets.
List<Spot> makeLayout(Random random) {
  final cells = [
    for (var y = 0; y < 3; y++)
      for (var x = 0; x < 4; x++)
        (
          x: (x + 0.5) / 4 + (random.nextDouble() - .5) * .08,
          y: (y + 0.5) / 3 + (random.nextDouble() - .5) * .08,
        ),
  ];
  cells.shuffle(random);
  return cells.take(clueCount).toList();
}

String encodeLayout(List<Spot> spots) => jsonEncode([
  for (final s in spots) [s.x, s.y],
]);
List<Spot> decodeLayout(String data) => [
  for (final pair in jsonDecode(data) as List)
    (x: (pair[0] as num).toDouble(), y: (pair[1] as num).toDouble()),
];

/// The score is a projection of unique server discoveries, never a running
/// total supplied by a host, player, or request retry.
RoundScore scoreFor(Iterable<int> ids, int elapsed, int duration) {
  final count = ids.where((i) => i >= 0 && i < clueCount).toSet().length;
  final won = count == clueCount;
  return RoundScore(
    cluesFound: count,
    totalClues: clueCount,
    points: count * pointsPerClue,
    durationMs: won
        ? duration.clamp(holdMs, roundMs)
        : elapsed.clamp(0, roundMs),
    finished: won || elapsed >= roundMs,
    won: won,
  );
}

class OverlapEngine {
  OverlapEngine(
    this.spots, {
    Iterable<int> discoveries = const [],
    this.duration = roundMs,
  }) : _found = {
         for (final id in discoveries)
           if (id >= 0 && id < clueCount) id,
       } {
    if (spots.length != clueCount) throw ArgumentError('Unexpected clue count');
  }
  final List<Spot> spots;
  final Set<int> _found;
  final _lights = <String, TorchState>{};
  final _contacts = List.generate(clueCount, (_) => <String, int>{});
  final earnedBy = <int, ({int elapsed, List<String> tickets})>{};
  int duration;
  int _elapsed = 0;
  List<int> get found => _found.toList()..sort();
  bool get finished => _found.length == clueCount || _elapsed >= roundMs;

  /// Advance before changing any position, so a delayed timer cannot undo
  /// a valid hold or extend a short hold past the deadline.
  void advance(int elapsed) {
    if (finished) return;
    _elapsed = elapsed.clamp(_elapsed, roundMs);
    for (var i = 0; i < clueCount; i++) {
      if (_found.contains(i)) continue;
      final times = _contacts[i].values.toList()..sort();
      if (times.length < 2) continue;
      final earned = times[1] + holdMs;
      if (earned <= _elapsed) {
        _found.add(i);
        earnedBy[i] = (
          elapsed: earned,
          tickets: [
            for (final contact in _contacts[i].entries)
              if (contact.value + holdMs <= earned) contact.key,
          ],
        );
        if (_found.length == clueCount) duration = earned;
      }
    }
  }

  void move(String ticket, TorchState state, int elapsed) {
    advance(elapsed);
    if (finished) return;
    if (!state.x.isFinite ||
        !state.y.isFinite ||
        state.x < 0 ||
        state.x > 1 ||
        state.y < 0 ||
        state.y > 1) {
      disconnect(ticket, elapsed);
      return;
    }
    _lights[ticket] = state;
    for (var i = 0; i < clueCount; i++) {
      if (_found.contains(i)) continue;
      if (distanceSquared((x: state.x, y: state.y), spots[i]) <=
          radius * radius) {
        _contacts[i].putIfAbsent(ticket, () => _elapsed);
      } else {
        _contacts[i].remove(ticket);
      }
    }
  }

  // A suppressed packet cannot start a hold, but leaving a clue always
  // breaks one. This prevents a rapid off/on burst from earning time.
  void observeSuppressed(String ticket, TorchState state, int elapsed) {
    advance(elapsed);
    if (finished) return;
    for (var i = 0; i < clueCount; i++) {
      if (_contacts[i].containsKey(ticket) &&
          distanceSquared((x: state.x, y: state.y), spots[i]) >
              radius * radius) {
        _contacts[i].remove(ticket);
      }
    }
  }

  void disconnect(String ticket, int elapsed) {
    advance(elapsed);
    _lights.remove(ticket);
    for (final contacts in _contacts) {
      contacts.remove(ticket);
    }
  }

  HostFrame frame() {
    final score = scoreFor(_found, _elapsed, duration);
    return HostFrame(
      torches: _lights.values.toList(),
      timeLeftMs: finished ? 0 : roundMs - _elapsed,
      score: score,
      visibleClues: [
        for (var i = 0; i < clueCount; i++)
          if (_found.contains(i) || (!finished && _contacts[i].isNotEmpty))
            VisibleClue(
              clueId: i,
              x: spots[i].x,
              y: spots[i].y,
              assetName: 'clue_${i + 1}',
              state: _found.contains(i) ? 'found' : 'glimmer',
            ),
      ],
    );
  }
}

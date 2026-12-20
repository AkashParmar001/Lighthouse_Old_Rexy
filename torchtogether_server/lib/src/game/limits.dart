import 'dart:async';
import 'activity.dart';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

/// Per-process fixed windows. Do not trust caller-provided forwarding headers.
/// Keep separate budgets so failed joins cannot starve in-progress rounds.
enum Operation {
  create(12, 60),
  join(80, 60),
  start(30, 60),
  poll(120, 1),
  stream(60, 10),
  resume(36, 10),
  history(60, 10);

  const Operation(this.limit, this.seconds);
  final int limit;
  final int seconds;
}

class RequestLimits {
  RequestLimits({this.maxPeers = 4096});
  final int maxPeers;
  final _clock = Stopwatch()..start();
  final _windows = <Operation, ({int index, Map<String, int> counts})>{};

  void check(Operation op, String peer, {int? milliseconds}) {
    final index =
        (milliseconds ?? _clock.elapsedMilliseconds) ~/ (op.seconds * 1000);
    var window = _windows[op];
    if (window == null || window.index != index) {
      window = (index: index, counts: <String, int>{});
      _windows[op] = window;
    }
    final counts = window.counts;
    final used = counts[peer] ?? 0;
    if (used >= op.limit || (used == 0 && counts.length >= maxPeers)) {
      throw RoomException(message: 'Too many requests. Try again later.');
    }
    counts[peer] = used + 1;
  }
}

final _limits = RequestLimits();
final _code = RegExp(r'^[A-HJ-NP-Z2-9]{6}$');
final _key = RegExp(r'^[0-9a-f]{48}$');

void guard(Session session, Operation op, {String? code, String? key}) {
  final peer =
      session.request?.connectionInfo.remote.address.toString() ?? 'local';
  try {
    _limits.check(op, peer);
    if (code != null && (code.length != 6 || !_code.hasMatch(code))) {
      throw RoomException(message: 'Room unavailable.');
    }
    if (key != null && (key.length != 48 || !_key.hasMatch(key))) {
      throw RoomException(message: 'Invalid key.');
    }
  } on RoomException {
    unawaited(audit(session, op.name, 'request_rejected'));
    rethrow;
  }
}

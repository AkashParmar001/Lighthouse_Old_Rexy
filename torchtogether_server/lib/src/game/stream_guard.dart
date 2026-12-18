import 'dart:async';
import '../generated/protocol.dart';
import 'room_manager.dart';

/// Only the current connection may update or clear a player's light.
class SenderLease {
  SenderLease(this.player);
  final Player player;
  final _replaced = StreamController<void>.broadcast();
  Stream<void> get replaced => _replaced.stream;
  bool get active => !_replaced.isClosed;
  void retire() {
    player.connected = false;
    unawaited(_replaced.close());
  }
}

/// Keep a player's monotonic update clock through disconnects until round end.
class StreamGuard {
  final _players = <String, Player>{};
  final _leases = <String, SenderLease>{};
  final _watchers = <String, int>{};

  SenderLease connect(String id, Player candidate, DateTime deadline) {
    final player = acquire(id, candidate, deadline);
    return _leases[id] = SenderLease(player);
  }

  bool release(String id, SenderLease lease) {
    if (!identical(_leases[id], lease)) return false;
    _leases.remove(id);
    lease.retire();
    return true;
  }

  void replace(String id) {
    final lease = _leases[id];
    if (lease != null) release(id, lease);
  }

  Player acquire(String id, Player candidate, DateTime deadline) {
    final remaining = deadline.difference(DateTime.now().toUtc());
    if (remaining <= Duration.zero) reject('Room unavailable.');
    final player = _players.putIfAbsent(id, () {
      Timer(remaining, () {
        replace(id);
        _players.remove(id);
      });
      return candidate;
    });
    if (player.connected) reject('Already connected.');
    player.connected = true;
    return player;
  }

  void watch(String channel) {
    final count = _watchers[channel] ?? 0;
    if (count >= 3) reject('Too many host screens.');
    _watchers[channel] = count + 1;
  }

  void unwatch(String channel) {
    final count = _watchers[channel] ?? 0;
    if (count <= 1) {
      _watchers.remove(channel);
    } else {
      _watchers[channel] = count - 1;
    }
  }
}

/// Close idle streams at the deadline as well as busy streams. Cancellation
/// must release the underlying Serverpod subscription exactly once.
Stream<TorchState> untilEnd(
  Stream<TorchState> source,
  DateTime deadline, {
  Stream<void>? stopped,
  Stream<void>? replaced,
}) {
  late StreamSubscription<TorchState> sub;
  Timer? end;
  StreamSubscription<void>? stop, replacement;
  final output = StreamController<TorchState>();
  output.onListen = () {
    final remaining = deadline.difference(DateTime.now().toUtc());
    if (remaining <= Duration.zero) {
      unawaited(output.close());
      return;
    }
    replacement = replaced?.listen(null, onDone: () => output.close());
    stop = stopped?.listen(null, onDone: () => output.close());
    end = Timer(remaining, () => output.close());
    sub = source.listen(
      (event) {
        if (output.isClosed) return;
        if (!DateTime.now().toUtc().isBefore(deadline)) {
          unawaited(output.close());
        } else {
          output.add(event);
        }
      },
      onError: (Object e, StackTrace trace) {
        if (!output.isClosed) output.addError(e, trace);
      },
      onDone: output.close,
    );
    output.onPause = sub.pause;
    output.onResume = sub.resume;
    output.onCancel = () async {
      end?.cancel();
      await replacement?.cancel();
      await stop?.cancel();
      await sub.cancel();
    };
  };
  return output.stream;
}

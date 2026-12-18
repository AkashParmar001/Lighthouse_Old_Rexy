import 'dart:async';
import '../generated/protocol.dart';
import 'room_manager.dart';

/// Keep a player's monotonic update clock through disconnects until round end.
class StreamGuard {
  final _players = <String, Player>{};
  final _watchers = <String, int>{};

  Player acquire(String id, Player candidate, DateTime deadline) {
    final remaining = deadline.difference(DateTime.now().toUtc());
    if (remaining <= Duration.zero) reject('Room unavailable.');
    final player = _players.putIfAbsent(id, () {
      Timer(remaining, () => _players.remove(id));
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
}) {
  late StreamSubscription<TorchState> sub;
  Timer? end;
  StreamSubscription<void>? stop;
  final output = StreamController<TorchState>();
  output.onListen = () {
    final remaining = deadline.difference(DateTime.now().toUtc());
    if (remaining <= Duration.zero) {
      unawaited(output.close());
      return;
    }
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
      await stop?.cancel();
      await sub.cancel();
    };
  };
  return output.stream;
}

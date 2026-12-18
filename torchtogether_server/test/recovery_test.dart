import 'dart:async';
import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/room_manager.dart';
import 'package:torchtogether_server/src/game/stream_guard.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';

void main() {
  test('an old upload cannot disconnect or reset the replacement', () async {
    final streams = StreamGuard();
    final until = DateTime.now().toUtc().add(const Duration(seconds: 30));
    SenderLease acquire() =>
        streams.connect('id', Player('A', '#111111'), until);
    final first = acquire();
    final point = TorchState(x: 0.2, y: 0.3, color: 'fake');
    first.player.accept(point, elapsedMs: 0);
    final source = StreamController<TorchState>();
    final done = untilEnd(
      source.stream,
      until,
      replaced: first.replaced,
    ).drain<void>();
    expect(acquire, throwsA(isA<RoomException>()));
    streams.replace('id');
    final second = acquire();
    expect(first.active, isFalse);
    expect(streams.release('id', first), isFalse);
    expect(second.player.accept(point, elapsedMs: 20), isNull);
    expect(second.active, isTrue);
    expect(acquire, throwsA(isA<RoomException>()));
    await done.timeout(const Duration(seconds: 1));
    expect(source.hasListener, isFalse);
    await source.close();
    expect(streams.release('id', second), isTrue);
  });
}

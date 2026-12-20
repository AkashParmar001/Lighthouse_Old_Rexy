import 'package:torchtogether_server/src/game/game_endpoint.dart';
import 'dart:async';
import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/overlap_engine.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Authoritative game',
    (builder, api) {
      test(
        'timeout preserves partial score after the lobby is pruned',
        () async {
          final h = await api.room.create(builder);
          final code = h.roomCode;
          final a = await api.room.join(builder, code, 'One');
          await api.room.join(builder, code, 'Two');
          await api.room.start(builder, code, h.hostKey);
          final session = builder.build();
          try {
            final room = (await SavedRoom.db.findFirstRow(
              session,
              where: (t) => t.code.equals(code),
            ))!;
            final record = (await RoundRecord.db.findFirstRow(
              session,
              where: (t) => t.roomId.equals(room.id!),
            ))!;
            record.foundIds = [1, 3];
            record.deadline = DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            );
            room.expiresAt = record.deadline;
            await RoundRecord.db.updateRow(session, record);
            await SavedRoom.db.updateRow(session, room);
            await api.room.create(builder);
            expect(await SavedRoom.db.findById(session, room.id!), isNull);
            final score = await api.game.result(builder, code, a.playerKey);
            expect(score.finished, isTrue);
            expect(score.won, isFalse);
            expect(score.durationMs, roundMs);
            expect(score.points, 200);
          } finally {
            await session.close();
          }
        },
      );
      test(
        'real streams produce one private, durable, validated team win',
        () async {
          final h = await api.room.create(builder);
          final code = h.roomCode;
          final a = await api.room.join(builder, code, 'A');
          final b = await api.room.join(builder, code, 'B');
          final other = await api.room.create(builder);
          final denied = throwsA(isA<RoomException>());
          await expectLater(api.game.result(builder, code, h.hostKey), denied);
          await api.room.start(builder, code, h.hostKey);
          await expectLater(
            api.game.result(builder, code, other.hostKey),
            denied,
          );
          await expectLater(
            api.game.hostFrames(builder, code, a.playerKey).first,
            denied,
          );
          final session = builder.build();
          // Serverpod 4.2's generated test adapter calls stream.first for a
          // Future<void> upload. Call the real endpoint with independent test
          // sessions so normal zero-output stream completion can be tested.
          final phoneA = builder.build();
          final phoneB = builder.build();
          final left = StreamController<TorchState>();
          final right = StreamController<TorchState>();
          final frames = StreamIterator(
            api.game.hostFrames(builder, code, h.hostKey),
          );
          Future<HostFrame> next() async {
            if (!await frames.moveNext().timeout(const Duration(seconds: 4))) {
              fail('Missing frame');
            }
            return frames.current;
          }

          try {
            final record = (await RoundRecord.db.findFirstRow(
              session,
              where: (t) => t.code.equals(code),
            ))!;
            // Read hidden locations only from the isolated test database.
            final spots = decodeLayout(record.layout);
            expect((await next()).visibleClues, isEmpty);
            final both = Future.wait([
              GameEndpoint().sendPlayerTorch(
                phoneA,
                code,
                a.playerKey,
                left.stream,
              ),
              GameEndpoint().sendPlayerTorch(
                phoneB,
                code,
                b.playerKey,
                right.stream,
              ),
            ]);
            TorchState position(int i) =>
                TorchState(x: spots[i].x, y: spots[i].y, color: '#FAKE');
            left.add(position(0));
            var frame = await next();
            while (frame.torches.isEmpty) {
              frame = await next();
            }
            expect(frame.torches.single.color, a.color);
            expect(frame.visibleClues.single.state, 'glimmer');
            expect(frame.score.points, 0);
            for (var i = 0; i < clueCount; i++) {
              left.add(position(i));
              right.add(position(i));
              do {
                frame = await next();
              } while (frame.score.cluesFound < i + 1);
              expect(frame.score.points, (i + 1) * pointsPerClue);
              expect(frame.visibleClues, hasLength(i + 1));
            }
            expect(frame.score.won, isTrue);
            expect(frame.timeLeftMs, 0);
            await both.timeout(const Duration(seconds: 4));
            final result = await api.game.result(builder, code, b.playerKey);
            expect(result.points, 500);
            expect(result.durationMs, frame.score.durationMs);
            expect(result.durationMs, greaterThanOrEqualTo(5000));
            final saved = (await RoundRecord.db.findById(session, record.id!))!;
            expect(saved.foundIds, [0, 1, 2, 3, 4]);
            expect(saved.durationMs, result.durationMs);
            expect(await ClueDiscovery.db.count(session), 5);
            expect(await ClueContributor.db.count(session), 10);
            expect(
              await PlayerConnection.db.count(
                session,
                where: (t) => t.closed.notEquals(null),
              ),
              2,
            );
            expect(await SecurityEvent.db.count(session), greaterThan(0));
            final lifetime = await api.player.lifetime(
              builder,
              playerKey: a.playerKey,
            );
            expect(
              [lifetime.matches, lifetime.contributions, lifetime.totalPoints],
              [1, 5, 500],
            );
            await expectLater(
              api.room.status(builder, code, h.hostKey),
              denied,
            );
            await expectLater(
              api.game.result(builder, code, other.hostKey),
              denied,
            );
          } finally {
            await frames.cancel();
            unawaited(left.close());
            unawaited(right.close());
            await phoneA.close();
            await phoneB.close();
            await session.close();
          }
        },
      );
    },
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

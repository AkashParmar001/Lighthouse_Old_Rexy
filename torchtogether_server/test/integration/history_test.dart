import 'package:test/test.dart';
import 'package:torchtogether_server/src/game/retention.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  test('retention bounds', () {
    expect(retentionDays(null), 30);
    for (final v in ['0', '366', 'bad']) {
      expect(() => retentionDays(v), throwsStateError);
    }
  });
  withServerpod(
    'History',
    (builder, api) {
      test('guest isolation, team scores, paging and retention', () async {
        final s = builder.build();
        final denied = throwsA(isA<RoomException>());
        try {
          final h = await api.room.create(builder);
          final a = await api.room.join(builder, h.roomCode, 'One');
          final b = await api.room.join(builder, h.roomCode, 'Two');
          Future<PlayerStats> stats(String key) =>
              api.player.stats(builder, playerKey: key);
          await expectLater(stats(h.hostKey), denied);
          await api.room.start(builder, h.roomCode, h.hostKey);
          expect((await stats(a.playerKey)).matches, 0);
          final r = (await RoundRecord.db.findFirstRow(s))!;
          r.foundIds = [0, 1];
          r.deadline = DateTime.now().toUtc().subtract(
            const Duration(minutes: 1),
          );
          await RoundRecord.db.updateRow(s, r);
          final room = (await SavedRoom.db.findById(s, r.roomId))!;
          room.expiresAt = r.deadline;
          await SavedRoom.db.updateRow(s, room);
          await pruneHistory(s);
          expect(await RoomMember.db.count(s), 0);
          expect((await stats(a.playerKey)).totalPoints, 200);
          final next = await api.room.create(builder);
          final key = (await api.room.joinReturning(
            builder,
            next.roomCode,
            'Another',
            a.playerKey,
          )).playerKey;
          expect(key, isNot(a.playerKey));
          await expectLater(
            api.room.joinReturning(
              builder,
              next.roomCode,
              'Again',
              a.playerKey,
            ),
            denied,
          );
          await api.room.join(builder, next.roomCode, 'Two');
          await api.room.start(builder, next.roomCode, next.hostKey);
          final win = (await RoundRecord.db.findFirstRow(
            s,
            where: (t) => t.code.equals(next.roomCode),
          ))!;
          win.foundIds = [0, 1, 2, 3, 4];
          win.durationMs = 7000;
          await RoundRecord.db.updateRow(s, win);
          for (final ticket in [key, a.playerKey]) {
            final p = await stats(ticket);
            expect(
              [p.matches, p.wins, p.totalPoints, p.bestTimeMs],
              [2, 1, 700, 7000],
            );
          }
          expect((await stats(b.playerKey)).matches, 1);
          final page = (await api.player.matches(
            builder,
            playerKey: key,
            limit: 1,
          )).single;
          expect(page.score.points, 500);
          expect(
            (await api.player.matches(
              builder,
              playerKey: key,
              before: page.matchId,
              limit: 1,
            )).single.matchId,
            r.id,
          );
          await expectLater(
            api.player.matches(builder, playerKey: key, limit: 51),
            denied,
          );
          r.deadline = historyCutoff.subtract(const Duration(minutes: 1));
          await RoundRecord.db.updateRow(s, r);
          expect((await stats(key)).matches, 1);
          await expectLater(stats(a.playerKey), denied);
          await expectLater(
            api.game.result(builder, h.roomCode, a.playerKey),
            denied,
          );
          await pruneHistory(s);
          expect(await pruneHistory(s), 0);
          expect(await PlayerProfile.db.count(s), 2);
          expect(await MatchSeat.db.count(s), 2);
          expect(await RoomMember.db.count(s), 2);
        } finally {
          await s.close();
        }
      });

      test('account history requires the signed-in identity', () async {
        final signed = builder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            'player-a',
            {},
            authId: 'session-a',
          ),
        );
        final other = builder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            'player-b',
            {},
            authId: 'session-b',
          ),
        );
        final h = await api.room.create(builder);
        final a = await api.room.join(signed, h.roomCode, 'Signed');
        final denied = throwsA(isA<RoomException>());
        expect((await api.player.stats(signed)).matches, 0);
        await expectLater(api.player.stats(other), denied);
        await expectLater(
          api.player.stats(builder, playerKey: a.playerKey),
          denied,
        );
        await expectLater(api.room.join(signed, h.roomCode, 'Twice'), denied);
      });
    },
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

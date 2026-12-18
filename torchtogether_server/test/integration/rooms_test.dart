import 'package:test/test.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

Future<bool> accepted(Future<dynamic> call) async {
  try {
    await call;
    return true;
  } on RoomException {
    return false;
  }
}

void main() {
  final denied = throwsA(isA<RoomException>());
  // Independent connections and real commits exercise PostgreSQL row locks.
  withServerpod(
    'Room database',
    (builder, endpoints) {
      final api = endpoints.room;
      test(
        'parallel joins preserve unique seats and only one start succeeds',
        () async {
          final h = await api.create(builder);
          final code = h.roomCode;
          final first = await Future.wait([
            for (final name in ['Nova', ' NOVA '])
              accepted(api.join(builder, code, name)),
          ]);
          expect(first.where((ok) => ok), hasLength(1));
          final joins = await Future.wait([
            for (var i = 0; i < 16; i++)
              accepted(api.join(builder, code, 'Light $i')),
          ]);
          expect(joins.where((ok) => ok), hasLength(11));
          expect(
            (await api.roster(builder, code, h.hostKey)).toSet(),
            hasLength(12),
          );
          final starts = await Future.wait([
            for (var i = 0; i < 4; i++)
              accepted(api.start(builder, code, h.hostKey)),
          ]);
          expect(starts.where((ok) => ok), hasLength(1));
          expect(
            await api.status(builder, code, h.hostKey),
            inInclusiveRange(1, 90),
          );
          await expectLater(api.join(builder, code, 'Late'), denied);
        },
      );
      test(
        'private tickets, cross-room isolation and expired room cleanup',
        () async {
          final h = await api.create(builder);
          final other = await api.create(builder);
          final code = h.roomCode;
          final p = await api.join(builder, code, 'Beam');
          expect(await api.status(builder, code, p.playerKey), 0);
          await expectLater(api.status(builder, code, other.hostKey), denied);
          await expectLater(api.roster(builder, code, p.playerKey), denied);
          await expectLater(api.start(builder, code, p.playerKey), denied);
          await expectLater(api.status(builder, code, 'x' * 10000), denied);
          final session = builder.build();
          try {
            final row = (await SavedRoom.db.findFirstRow(
              session,
              where: (t) => t.code.equals(code),
            ))!;
            expect(row.hostDigest, isNot(h.hostKey));
            expect(row.members, isNot(contains(p.playerKey)));
            row.expiresAt = DateTime.utc(2000);
            await SavedRoom.db.updateRow(session, row);
            await expectLater(api.status(builder, code, h.hostKey), denied);
            await expectLater(api.join(builder, code, 'Late'), denied);
            await api.create(builder);
            expect(await SavedRoom.db.findById(session, row.id!), isNull);
          } finally {
            await session.close();
          }
        },
      );
      test(
        'concurrent creation at capacity admits exactly one final room',
        () async {
          final session = builder.build();
          try {
            final count = await SavedRoom.db.count(session);
            await SavedRoom.db.insert(session, [
              for (var i = count; i < 255; i++)
                SavedRoom(
                  code: 'seed-$i',
                  hostDigest: 'test',
                  members: '[]',
                  started: false,
                  expiresAt: DateTime.now().toUtc().add(
                    const Duration(minutes: 5),
                  ),
                ),
            ]);
            final attempts = await Future.wait([
              for (var i = 0; i < 4; i++) accepted(api.create(builder)),
            ]);
            expect(attempts.where((ok) => ok), hasLength(1));
            expect(await SavedRoom.db.count(session), 256);
          } finally {
            await SavedRoom.db.deleteWhere(
              session,
              where: (t) => t.hostDigest.equals('test'),
            );
            await session.close();
          }
        },
      );
    },
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

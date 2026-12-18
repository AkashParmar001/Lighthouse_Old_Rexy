import 'package:test/test.dart';
import 'package:torchtogether_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Resume authorization',
    (builder, api) {
      test(
        'requires original room and player credential; never creates a new seat',
        () async {
          final h = await api.room.create(builder);
          final code = h.roomCode;
          final a = await api.room.join(builder, code, 'A');
          await api.room.join(builder, code, 'B');
          final other = await api.room.create(builder);
          final outsider = await api.room.join(builder, other.roomCode, 'C');
          final denied = throwsA(isA<RoomException>());
          Future<JoinTicket> resume(String key) =>
              api.game.resumePlayer(builder, code, key);
          await expectLater(resume(a.playerKey), denied);
          await api.room.start(builder, code, h.hostKey);
          for (final key in [outsider.playerKey, h.hostKey, 'A', '0' * 48]) {
            await expectLater(resume(key), denied);
          }
          final ticket = await resume(a.playerKey);
          expect(ticket.roomCode, code);
          expect(ticket.playerKey, a.playerKey);
          expect(ticket.color, a.color);
          expect(await api.room.roster(builder, code, h.hostKey), ['A', 'B']);
          final s = builder.build();
          try {
            final room = (await SavedRoom.db.findFirstRow(
              s,
              where: (t) => t.code.equals(code),
            ))!;
            room.expiresAt = DateTime.utc(2000);
            await SavedRoom.db.updateRow(s, room);
            await expectLater(resume(a.playerKey), denied);
          } finally {
            await s.close();
          }
        },
      );
    },
    ephemeralDatabase: true,
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

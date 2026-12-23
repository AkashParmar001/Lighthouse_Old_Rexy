import 'dart:async';
import 'dart:convert';

import 'package:serverpod/serverpod.dart';

/// Private single-host stream. PostgreSQL stores the most recent checkpoint,
/// not the raw movement history. The shared secret never goes to a browser.
class ExpeditionStream extends Route {
  ExpeditionStream(this.pod, this.secret);
  final Serverpod pod;
  final String secret;

  Future<void> initialize() => pod.withSession((s) async {
    await s.db.unsafeExecute('''
      CREATE TABLE IF NOT EXISTS luma_local_checkpoint (
        code text PRIMARY KEY, snapshot text NOT NULL,
        updated timestamptz NOT NULL DEFAULT now()
      )
    ''');
    await s.db.unsafeExecute(
      "DELETE FROM luma_local_checkpoint WHERE updated < now() - interval '24 hours'",
    );
  });

  Future<List<dynamic>> restore() => pod.withSession((s) async {
    final rows = await s.db.unsafeQuery(
      "SELECT code,snapshot FROM luma_local_checkpoint WHERE updated > now() - interval '24 hours' ORDER BY updated DESC LIMIT 64",
    );
    return [
      for (final row in rows) [row[0], jsonDecode(row[1] as String)],
    ];
  }, enableLogging: false);

  Future<void> save(String code, Object snapshot) => pod.withSession((s) async {
    await s.db.unsafeExecute(
      '''
      INSERT INTO luma_local_checkpoint(code,snapshot) VALUES(@code,@data)
      ON CONFLICT(code) DO UPDATE SET snapshot=excluded.snapshot,updated=now()
    ''',
      parameters: QueryParameters.named({
        'code': code,
        'data': jsonEncode(snapshot),
      }),
    );
  }, enableLogging: false);

  @override
  Result handleCall(Session session, Request request) {
    return WebSocketUpgrade((socket) async {
      var ready = false;
      final timeout = Timer(const Duration(seconds: 5), () {
        if (!ready) unawaited(socket.tryClose(4001));
      });
      final rooms = <String, Map<int, dynamic>>{};
      try {
        await for (final event in socket.events) {
          if (event is! TextDataReceived) break;
          if (event.text.length > 131072) break;
          final m = jsonDecode(event.text) as Map<String, dynamic>;
          if (!ready) {
            if (m['secret'] != secret) break;
            ready = true;
            timeout.cancel();
            socket.trySendText('{"ready":true}');
            continue;
          }
          final id = m['id'];
          final code = m['code'] as String;
          if (!RegExp(r'^[A-Z0-9]{3,10}$').hasMatch(code)) break;
          if (m['op'] == 'restore') {
            socket.trySendText(jsonEncode({'id': id, 'data': await restore()}));
            continue;
          }
          if (m['op'] == 'save') {
            await save(code, m['snapshot'] as Object);
            socket.trySendText(jsonEncode({'id': id, 'data': true}));
            continue;
          }
          final seats = rooms.putIfAbsent(code, () => {});
          final active = (m['active'] as List).cast<int>();
          seats.removeWhere((k, _) => !active.contains(k));
          for (final player in m['players'] as List) {
            final seat = player['seat'] as int;
            if (seat < 0 ||
                seat >= 12 ||
                seat % 4 != player['avatar'] ||
                !active.contains(seat)) {
              continue;
            }
            if ((player['x'] as num).abs() > 86 ||
                (player['z'] as num).abs() > 86) {
              continue;
            }
            seats[seat] = player;
          }
          socket.trySendText(
            jsonEncode({'id': id, 'data': seats.values.toList()}),
          );
        }
      } catch (e) {
        session.log('Expedition connection interrupted: ${e.runtimeType}');
      } finally {
        timeout.cancel();
        await socket.tryClose();
      }
    });
  }
}

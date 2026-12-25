import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final key = Platform.environment['LUMA_CLOUD_KEY']!;
  const uri = 'ws://127.0.0.1:18682/expedition/v1/live';
  final rejected = await WebSocket.connect(uri);
  rejected.add(jsonEncode({'secret': 'invalid'}));
  if (await rejected.isEmpty.timeout(const Duration(seconds: 7)) == false) {
    throw StateError('Unauthenticated stream accepted');
  }
  final socket = await WebSocket.connect(uri);
  final events = StreamIterator(socket);
  Future<dynamic> send(Map<String, dynamic> data) async {
    socket.add(jsonEncode(data));
    if (!await events.moveNext().timeout(const Duration(seconds: 8))) {
      throw StateError('Checkpoint stream closed');
    }
    return jsonDecode(events.current as String);
  }

  try {
    if ((await send({'secret': key}))['ready'] != true)
      throw StateError('Auth failed');
    final pong = await send({'id': 0, 'op': 'ping'});
    if (pong['id'] != 0 || pong['data'] != true) {
      throw StateError('Heartbeat failed');
    }
    await send({
      'id': 1,
      'op': 'save',
      'code': 'PILOT',
      'snapshot': {'players': [], 'book': [], 'size': 1},
    });
    final rows =
        (await send({'id': 2, 'op': 'restore', 'code': 'ALL'}))['data'] as List;
    if (!rows.any((r) => r[0] == 'PILOT' && r[1]['size'] == 1))
      throw StateError('Restore failed');
    print(
      'PASS production key rejection, authentication, checkpoint and restore',
    );
  } finally {
    await events.cancel();
    await socket.close();
  }
}

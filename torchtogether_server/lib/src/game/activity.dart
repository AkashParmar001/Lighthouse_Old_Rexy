import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

// Only server-defined categories are stored. Bound writes during bursts.
final _lastEvent = <String, DateTime>{};
Future<void> audit(Session s, String operation, String kind) async {
  final now = DateTime.now().toUtc();
  final key = '$operation/$kind';
  final last = _lastEvent[key];
  if (last != null && now.difference(last).inSeconds < 5) return;
  _lastEvent[key] = now;
  try {
    await s.serverpod.withSession(
      (db) => SecurityEvent.db.insertRow(
        db,
        SecurityEvent(occurred: now, kind: kind, operation: operation),
      ),
      enableLogging: false,
    );
  } catch (_) {
    s.log('Security event storage unavailable');
  }
}

Future<int> openConnection(Session s, int round, String hash) async {
  final seat = await MatchSeat.db.findFirstRow(
    s,
    where: (t) => t.roundId.equals(round) & t.ticketDigest.equals(hash),
  );
  if (seat == null) throw RoomException(message: 'Player unavailable.');
  final row = await PlayerConnection.db.insertRow(
    s,
    PlayerConnection(
      seatId: seat.id!,
      opened: DateTime.now().toUtc(),
      reason: 'active',
    ),
  );
  return row.id!;
}

Future<void> closeConnection(Session s, int id, String reason) async {
  await s.db.unsafeExecute(
    'UPDATE torch_player_session SET closed=@now, reason=@reason WHERE id=@id AND closed IS NULL',
    parameters: QueryParameters.named({
      'now': DateTime.now().toUtc(),
      'reason': reason,
      'id': id,
    }),
  );
}

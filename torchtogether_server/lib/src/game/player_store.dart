import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'room_manager.dart';
import 'retention.dart';
import 'overlap_engine.dart';

String? accountSubject(Session session) {
  final id = session.authenticated?.userIdentifier;
  return id == null ? null : 'account:${digest(id)}';
}

/// Guest tickets may only resolve guest profiles. An account's match ticket
/// must never grant access to the account's entire history.
Future<int> resolveProfile(
  Session s,
  String? previous, {
  Transaction? tx,
  String? newDigest,
}) async {
  final auth = accountSubject(s);
  if (previous != null) {
    if (auth != null) reject('Use your signed-in profile.');
    final hash = digest(previous);
    final rows = await s.db.unsafeQuery(
      '''
 SELECT p.id FROM torch_player p WHERE p.subject LIKE 'guest:%' AND p.id IN (
 SELECT m."playerId" FROM torch_member m JOIN torch_room r ON r.id=m."roomId"
 WHERE m."ticketDigest"=@hash AND r."expiresAt" > @now
 UNION ALL
 SELECT m."playerId" FROM torch_match_seat m JOIN torch_round r ON r.id=m."roundId"
 WHERE m."ticketDigest"=@hash AND r.deadline>@cutoff
 ) LIMIT 1 FOR KEY SHARE
 ''',
      parameters: QueryParameters.named({
        'hash': hash,
        'now': DateTime.now().toUtc(),
        'cutoff': historyCutoff,
      }),
      transaction: tx,
    );
    if (rows.isEmpty) reject('Player unavailable.');
    return rows.first[0] as int;
  }
  if (newDigest == null) {
    if (auth == null) reject('Player unavailable.');
    final profile = await PlayerProfile.db.findFirstRow(
      s,
      where: (t) => t.subject.equals(auth),
      transaction: tx,
    );
    if (profile == null) reject('Player unavailable.');
    return profile.id!;
  }
  final rows = await s.db.unsafeQuery(
    '''
 INSERT INTO torch_player(subject,"createdAt") VALUES(@subject,@now)
 ON CONFLICT(subject) DO UPDATE SET subject=EXCLUDED.subject RETURNING id
 ''',
    transaction: tx,
    parameters: QueryParameters.named({
      'subject': auth ?? 'guest:$newDigest',
      'now': DateTime.now().toUtc(),
    }),
  );
  return rows.first[0] as int;
}

Future<void> saveMember(
  Session s,
  Transaction tx,
  int roomId,
  JoinTicket ticket,
  String name,
  String? previous,
) async {
  final hash = digest(ticket.playerKey);
  final id = await resolveProfile(s, previous, tx: tx, newDigest: hash);
  if (await RoomMember.db.findFirstRow(
        s,
        where: (t) => t.roomId.equals(roomId) & t.playerId.equals(id),
        transaction: tx,
      ) !=
      null) {
    reject('Already joined this room.');
  }
  await RoomMember.db.insertRow(
    s,
    RoomMember(
      roomId: roomId,
      playerId: id,
      ticketDigest: hash,
      nickname: name,
      foldedName: name.toLowerCase(),
      color: ticket.color,
    ),
    transaction: tx,
  );
}

// One seat per player per match. Only persisted discoveries count, even
// when a round timed out without a connected client.
const _completed =
    '''
 WITH scores AS (
 SELECT m."roundId" AS id,r.deadline,r."durationMs" AS duration,
 (SELECT count(DISTINCT n::int) FROM json_array_elements_text(r."foundIds") a(n)
 WHERE n::int >=0 AND n::int < $clueCount) AS clues
 FROM torch_match_seat m JOIN torch_round r ON r.id=m."roundId"
 WHERE m."playerId"=@id AND r.deadline>@cutoff
 )
 ''';
Map<String, Object> _parameters(int id) => {
  'id': id,
  'now': DateTime.now().toUtc(),
  'cutoff': historyCutoff,
};

Future<PlayerStats> statistics(Session s, int id) async {
  final row = (await s.db.unsafeQuery('''
 $_completed
 SELECT COUNT(*), COUNT(*) FILTER(WHERE clues=$clueCount),
 COALESCE(SUM(clues),0)::bigint, MIN(duration) FILTER(WHERE clues=$clueCount)
 FROM scores WHERE deadline<=@now OR clues=$clueCount
 ''', parameters: QueryParameters.named(_parameters(id)))).single;
  final clues = row[2] as int;
  return PlayerStats(
    matches: row[0] as int,
    wins: row[1] as int,
    cluesFound: clues,
    totalPoints: clues * pointsPerClue,
    bestTimeMs: row[3] as int?,
  );
}

Future<List<MatchSummary>> history(
  Session s,
  int id,
  int? before,
  int limit,
) async {
  if (limit < 1 || limit > 50 || (before != null && before < 1)) {
    reject('Invalid page.');
  }
  final rows = await s.db.unsafeQuery(
    '''
 $_completed
 SELECT id,deadline,duration,clues FROM scores
 WHERE (deadline<=@now OR clues=$clueCount) AND id < @before
 ORDER BY id DESC LIMIT @limit
 ''',
    parameters: QueryParameters.named({
      ..._parameters(id),
      'before': before ?? 0x7fffffffffffffff,
      'limit': limit,
    }),
  );
  return [for (final row in rows) _summary(row)];
}

MatchSummary _summary(List<dynamic> row) {
  final duration = row[2] as int;
  final score = scoreFor(
    List.generate(row[3] as int, (i) => i),
    roundMs,
    duration,
  );
  return MatchSummary(
    matchId: row[0] as int,
    score: score,
    finishedAt: (row[1] as DateTime).toUtc().subtract(
      Duration(milliseconds: roundMs - score.durationMs),
    ),
  );
}

import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'overlap_engine.dart';

// Reads and archival share the same scoring rules. Use one statement snapshot
// so readers never count both a deleted round and its rolled-up totals.
const _facts =
    '''
 SELECT m."playerId" AS player,
 (SELECT count(DISTINCT n::int) FROM json_array_elements_text(r."foundIds") a(n)
 WHERE n::int >= 0 AND n::int < $clueCount) AS clues,
 (SELECT count(*) FROM torch_clue_contributor c WHERE c."seatId"=m.id) AS assists,
 r."durationMs" AS duration, r.deadline
 FROM torch_match_seat m JOIN rounds r ON r.id=m."roundId"
''';
const _aggregate =
    '''
 SELECT player, count(*) AS games,
 count(*) FILTER (WHERE clues=$clueCount) AS wins,
 sum(clues)::bigint AS clues,
 min(duration) FILTER (WHERE clues=$clueCount) AS best,
 sum(assists)::bigint AS assists
 FROM facts WHERE deadline<=@now OR clues=$clueCount GROUP BY player
''';

Future<LifetimeStats> lifetimeStats(Session s, int id) async {
  final row = (await s.db.unsafeQuery(
    '''
 WITH rounds AS NOT MATERIALIZED (SELECT * FROM torch_round),
 facts AS ($_facts WHERE m."playerId"=@id),
 totals AS ($_aggregate UNION ALL
 SELECT "playerId",matches,wins,"cluesFound","bestTimeMs",contributions
 FROM torch_player_stats WHERE "playerId"=@id)
 SELECT coalesce(sum(games),0)::bigint, coalesce(sum(wins),0)::bigint,
 coalesce(sum(clues),0)::bigint,min(best),coalesce(sum(assists),0)::bigint FROM totals
 ''',
    parameters: QueryParameters.named({
      'id': id,
      'now': DateTime.now().toUtc(),
    }),
  )).single;
  final clues = row[2] as int;
  return LifetimeStats(
    matches: row[0] as int,
    wins: row[1] as int,
    cluesFound: clues,
    totalPoints: clues * pointsPerClue,
    bestTimeMs: row[3] as int?,
    contributions: row[4] as int,
  );
}

// Locked batches and a single transaction make retries safe. Aggregate before
// cascading seats. A failed insert rolls back the delete as well.
Future<int> archiveRounds(Session s, Transaction tx, DateTime cutoff) async {
  return s.db.unsafeExecute(
    '''
 WITH rounds AS MATERIALIZED (
 SELECT * FROM torch_round WHERE deadline<=@now
 ORDER BY deadline,id LIMIT 500 FOR UPDATE SKIP LOCKED),
 facts AS ($_facts), totals AS ($_aggregate),
 saved AS (
 INSERT INTO torch_player_stats AS a
 ("playerId",matches,wins,"cluesFound","totalPoints","bestTimeMs",contributions)
 SELECT player,games,wins,clues,clues*$pointsPerClue,best,assists FROM totals ORDER BY player
 ON CONFLICT ("playerId") DO UPDATE SET
 matches=a.matches+excluded.matches,wins=a.wins+excluded.wins,
 "cluesFound"=a."cluesFound"+excluded."cluesFound",
 "totalPoints"=a."totalPoints"+excluded."totalPoints",
 "bestTimeMs"=least(a."bestTimeMs",excluded."bestTimeMs"),
 contributions=a.contributions+excluded.contributions
 )
 DELETE FROM torch_round WHERE id IN (SELECT id FROM rounds)
 ''',
    transaction: tx,
    parameters: QueryParameters.named({'now': cutoff}),
  );
}

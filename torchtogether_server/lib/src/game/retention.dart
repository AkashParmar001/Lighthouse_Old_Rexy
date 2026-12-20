import 'dart:async';
import 'dart:io';
import 'package:serverpod/serverpod.dart';

import 'lifetime.dart';

int retentionDays(String? value) {
  if (value == null) return 30;
  final days = int.tryParse(value);
  if (days == null || days < 1 || days > 365) {
    throw StateError('TORCH_HISTORY_DAYS must be 1 through 365');
  }
  return days;
}

final historyDays = retentionDays(Platform.environment['TORCH_HISTORY_DAYS']);
DateTime get historyCutoff =>
    DateTime.now().toUtc().subtract(Duration(days: historyDays));

/// Rows are selected and deleted in the same transaction. Foreign keys
/// cascade only to dependent seats. Active profiles cannot be pruned.
Future<int> pruneHistory(Session s, {DateTime? at}) async {
  final now = at ?? DateTime.now().toUtc();
  return s.db.transaction((tx) async {
    final rooms = await s.db.unsafeExecute(
      '''
 DELETE FROM torch_room WHERE id IN (
 SELECT id FROM torch_room WHERE "expiresAt"<=@now
 ORDER BY "expiresAt" LIMIT 500 FOR UPDATE SKIP LOCKED)
 ''',
      transaction: tx,
      parameters: QueryParameters.named({'now': now}),
    );
    final rounds = await archiveRounds(
      s,
      tx,
      now.subtract(Duration(days: historyDays)),
    );
    final audit = await s.db.unsafeExecute(
      '''
 DELETE FROM torch_security_event WHERE id IN (
 SELECT id FROM torch_security_event WHERE occurred<=@cutoff
 ORDER BY occurred LIMIT 1000 FOR UPDATE SKIP LOCKED)
 ''',
      transaction: tx,
      parameters: QueryParameters.named({
        'cutoff': now.subtract(const Duration(days: 7)),
      }),
    );
    final interrupted = await s.db.unsafeExecute(
      '''
 UPDATE torch_player_session SET closed=opened+interval '90 seconds',reason='interrupted'
 WHERE id IN (SELECT id FROM torch_player_session WHERE closed IS NULL AND opened<=@cutoff
 LIMIT 500 FOR UPDATE SKIP LOCKED)
 ''',
      transaction: tx,
      parameters: QueryParameters.named({
        'cutoff': now.subtract(const Duration(seconds: 90)),
      }),
    );
    final players = await s.db.unsafeExecute('''
 DELETE FROM torch_player WHERE id IN (
 SELECT p.id FROM torch_player p
 WHERE NOT EXISTS(SELECT 1 FROM torch_member m WHERE m."playerId"=p.id)
 AND NOT EXISTS(SELECT 1 FROM torch_match_seat a WHERE a."playerId"=p.id)
 AND (p.subject LIKE 'guest:%' OR NOT EXISTS(SELECT 1 FROM torch_player_stats a WHERE a."playerId"=p.id))
 ORDER BY p.id LIMIT 1000 FOR UPDATE SKIP LOCKED)
 ''', transaction: tx);
    return interrupted + audit + rooms + rounds + players;
  });
}

void startRetention(Serverpod pod) {
  bool busy = false;
  Future<void> sweep() async {
    if (busy) return;
    busy = true;
    try {
      for (var batch = 0; batch < 10; batch++) {
        final removed = await pod.withSession(
          (s) => pruneHistory(s),
          enableLogging: false,
        );
        if (removed == 0) break;
      }
    } catch (e) {
      stderr.writeln(
        'History cleanup failed (${e.runtimeType}). Retrying next hour.',
      );
    } finally {
      busy = false;
    }
  }

  unawaited(sweep());
  Timer.periodic(const Duration(hours: 1), (_) => unawaited(sweep()));
}

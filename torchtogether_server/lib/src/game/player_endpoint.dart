import 'lifetime.dart';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'player_store.dart';
import 'limits.dart';

class PlayerEndpoint extends Endpoint {
  Future<LifetimeStats> lifetime(Session session, {String? playerKey}) async {
    guard(session, Operation.history, key: playerKey);
    return lifetimeStats(session, await resolveProfile(session, playerKey));
  }

  Future<PlayerStats> stats(Session session, {String? playerKey}) async {
    guard(session, Operation.history, key: playerKey);
    return statistics(session, await resolveProfile(session, playerKey));
  }

  Future<List<MatchSummary>> matches(
    Session session, {
    String? playerKey,
    int? before,
    int limit = 20,
  }) async {
    guard(session, Operation.history, key: playerKey);
    return history(
      session,
      await resolveProfile(session, playerKey),
      before,
      limit,
    );
  }
}

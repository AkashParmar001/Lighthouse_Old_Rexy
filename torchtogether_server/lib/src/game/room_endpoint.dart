import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'room_manager.dart';
import 'limits.dart';

class RoomEndpoint extends Endpoint {
  Future<HostTicket> create(Session session) => createRoom(session);

  Future<JoinTicket> join(Session session, String code, String nickname) async {
    validateNickname(nickname);
    return accessRoom(
      session,
      code,
      (m) => m.join(code, nickname),
      operation: Operation.join,
    );
  }

  /// Join a new room under the same guest identity with a fresh room ticket.
  Future<JoinTicket> joinReturning(
    Session session,
    String code,
    String nickname,
    String previousPlayerKey,
  ) async {
    validateNickname(nickname);
    return accessRoom(
      session,
      code,
      (m) => m.join(code, nickname),
      operation: Operation.join,
      key: previousPlayerKey,
    );
  }

  Future<void> start(Session session, String code, String hostKey) =>
      accessRoom(
        session,
        code,
        (m) => m.start(code, hostKey),
        operation: Operation.start,
        key: hostKey,
      );

  Future<List<String>> roster(Session session, String code, String hostKey) =>
      accessRoom(
        session,
        code,
        (m) => m.host(code, hostKey).players.values.map((p) => p.name).toList(),
        operation: Operation.poll,
        key: hostKey,
      );

  /// Remaining seconds, or zero while the lobby is open.
  Future<int> status(Session session, String code, String key) => accessRoom(
    session,
    code,
    (m) => m.status(code, key),
    operation: Operation.poll,
    key: key,
  );
}

/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class JoinTicket
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  JoinTicket._({
    required this.roomCode,
    required this.playerKey,
    required this.color,
  });

  factory JoinTicket({
    required String roomCode,
    required String playerKey,
    required String color,
  }) = _JoinTicketImpl;

  factory JoinTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return JoinTicket(
      roomCode: jsonSerialization['roomCode'] as String,
      playerKey: jsonSerialization['playerKey'] as String,
      color: jsonSerialization['color'] as String,
    );
  }

  String roomCode;

  String playerKey;

  String color;

  /// Returns a shallow copy of this [JoinTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  JoinTicket copyWith({
    String? roomCode,
    String? playerKey,
    String? color,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'JoinTicket',
      'roomCode': roomCode,
      'playerKey': playerKey,
      'color': color,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'JoinTicket',
      'roomCode': roomCode,
      'playerKey': playerKey,
      'color': color,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _JoinTicketImpl extends JoinTicket {
  _JoinTicketImpl({
    required String roomCode,
    required String playerKey,
    required String color,
  }) : super._(
         roomCode: roomCode,
         playerKey: playerKey,
         color: color,
       );

  /// Returns a shallow copy of this [JoinTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  JoinTicket copyWith({
    String? roomCode,
    String? playerKey,
    String? color,
  }) {
    return JoinTicket(
      roomCode: roomCode ?? this.roomCode,
      playerKey: playerKey ?? this.playerKey,
      color: color ?? this.color,
    );
  }
}

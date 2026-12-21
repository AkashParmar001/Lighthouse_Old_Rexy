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

abstract class HostTicket
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HostTicket._({
    required this.roomCode,
    required this.hostKey,
  });

  factory HostTicket({
    required String roomCode,
    required String hostKey,
  }) = _HostTicketImpl;

  factory HostTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return HostTicket(
      roomCode: jsonSerialization['roomCode'] as String,
      hostKey: jsonSerialization['hostKey'] as String,
    );
  }

  String roomCode;

  String hostKey;

  /// Returns a shallow copy of this [HostTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HostTicket copyWith({
    String? roomCode,
    String? hostKey,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HostTicket',
      'roomCode': roomCode,
      'hostKey': hostKey,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HostTicket',
      'roomCode': roomCode,
      'hostKey': hostKey,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _HostTicketImpl extends HostTicket {
  _HostTicketImpl({
    required String roomCode,
    required String hostKey,
  }) : super._(
         roomCode: roomCode,
         hostKey: hostKey,
       );

  /// Returns a shallow copy of this [HostTicket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HostTicket copyWith({
    String? roomCode,
    String? hostKey,
  }) {
    return HostTicket(
      roomCode: roomCode ?? this.roomCode,
      hostKey: hostKey ?? this.hostKey,
    );
  }
}

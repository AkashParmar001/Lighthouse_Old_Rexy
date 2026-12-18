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

abstract class VisibleClue
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VisibleClue._({
    required this.clueId,
    required this.x,
    required this.y,
    required this.assetName,
    required this.state,
  });

  factory VisibleClue({
    required int clueId,
    required double x,
    required double y,
    required String assetName,
    required String state,
  }) = _VisibleClueImpl;

  factory VisibleClue.fromJson(Map<String, dynamic> jsonSerialization) {
    return VisibleClue(
      clueId: jsonSerialization['clueId'] as int,
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
      assetName: jsonSerialization['assetName'] as String,
      state: jsonSerialization['state'] as String,
    );
  }

  int clueId;

  double x;

  double y;

  String assetName;

  String state;

  /// Returns a shallow copy of this [VisibleClue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VisibleClue copyWith({
    int? clueId,
    double? x,
    double? y,
    String? assetName,
    String? state,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VisibleClue',
      'clueId': clueId,
      'x': x,
      'y': y,
      'assetName': assetName,
      'state': state,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VisibleClue',
      'clueId': clueId,
      'x': x,
      'y': y,
      'assetName': assetName,
      'state': state,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _VisibleClueImpl extends VisibleClue {
  _VisibleClueImpl({
    required int clueId,
    required double x,
    required double y,
    required String assetName,
    required String state,
  }) : super._(
         clueId: clueId,
         x: x,
         y: y,
         assetName: assetName,
         state: state,
       );

  /// Returns a shallow copy of this [VisibleClue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VisibleClue copyWith({
    int? clueId,
    double? x,
    double? y,
    String? assetName,
    String? state,
  }) {
    return VisibleClue(
      clueId: clueId ?? this.clueId,
      x: x ?? this.x,
      y: y ?? this.y,
      assetName: assetName ?? this.assetName,
      state: state ?? this.state,
    );
  }
}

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

abstract class TorchState
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TorchState._({
    required this.color,
    required this.x,
    required this.y,
  });

  factory TorchState({
    required String color,
    required double x,
    required double y,
  }) = _TorchStateImpl;

  factory TorchState.fromJson(Map<String, dynamic> jsonSerialization) {
    return TorchState(
      color: jsonSerialization['color'] as String,
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
    );
  }

  /// The torch colour as a hexadecimal string, for example `#FFB74D`.
  String color;

  /// Horizontal position in the shared scene, from 0 to 1.
  double x;

  /// Vertical position in the shared scene, from 0 to 1.
  double y;

  /// Returns a shallow copy of this [TorchState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TorchState copyWith({
    String? color,
    double? x,
    double? y,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TorchState',
      'color': color,
      'x': x,
      'y': y,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TorchState',
      'color': color,
      'x': x,
      'y': y,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TorchStateImpl extends TorchState {
  _TorchStateImpl({
    required String color,
    required double x,
    required double y,
  }) : super._(
         color: color,
         x: x,
         y: y,
       );

  /// Returns a shallow copy of this [TorchState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TorchState copyWith({
    String? color,
    double? x,
    double? y,
  }) {
    return TorchState(
      color: color ?? this.color,
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }
}

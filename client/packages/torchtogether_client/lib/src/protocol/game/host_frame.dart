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
import 'package:torchtogether_client/src/protocol/protocol.dart' as _iikvr9uh;
import '../game/round_score.dart' as _iewtult1;
import '../game/torch_state.dart' as _itjgx3ij;
import '../game/visible_clue.dart' as _ilk0dsec;

abstract class HostFrame
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HostFrame._({
    required this.torches,
    required this.visibleClues,
    required this.timeLeftMs,
    required this.score,
  });

  factory HostFrame({
    required List<_itjgx3ij.TorchState> torches,
    required List<_ilk0dsec.VisibleClue> visibleClues,
    required int timeLeftMs,
    required _iewtult1.RoundScore score,
  }) = _HostFrameImpl;

  factory HostFrame.fromJson(Map<String, dynamic> jsonSerialization) {
    return HostFrame(
      torches: _iikvr9uh.Protocol().deserialize<List<_itjgx3ij.TorchState>>(
        jsonSerialization['torches'],
      ),
      visibleClues: _iikvr9uh.Protocol()
          .deserialize<List<_ilk0dsec.VisibleClue>>(
            jsonSerialization['visibleClues'],
          ),
      timeLeftMs: jsonSerialization['timeLeftMs'] as int,
      score: _iikvr9uh.Protocol().deserialize<_iewtult1.RoundScore>(
        jsonSerialization['score'],
      ),
    );
  }

  List<_itjgx3ij.TorchState> torches;

  List<_ilk0dsec.VisibleClue> visibleClues;

  int timeLeftMs;

  _iewtult1.RoundScore score;

  /// Returns a shallow copy of this [HostFrame]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HostFrame copyWith({
    List<_itjgx3ij.TorchState>? torches,
    List<_ilk0dsec.VisibleClue>? visibleClues,
    int? timeLeftMs,
    _iewtult1.RoundScore? score,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HostFrame',
      'torches': torches.toJson(valueToJson: (v) => v.toJson()),
      'visibleClues': visibleClues.toJson(valueToJson: (v) => v.toJson()),
      'timeLeftMs': timeLeftMs,
      'score': score.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HostFrame',
      'torches': torches.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'visibleClues': visibleClues.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'timeLeftMs': timeLeftMs,
      'score': score.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _HostFrameImpl extends HostFrame {
  _HostFrameImpl({
    required List<_itjgx3ij.TorchState> torches,
    required List<_ilk0dsec.VisibleClue> visibleClues,
    required int timeLeftMs,
    required _iewtult1.RoundScore score,
  }) : super._(
         torches: torches,
         visibleClues: visibleClues,
         timeLeftMs: timeLeftMs,
         score: score,
       );

  /// Returns a shallow copy of this [HostFrame]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HostFrame copyWith({
    List<_itjgx3ij.TorchState>? torches,
    List<_ilk0dsec.VisibleClue>? visibleClues,
    int? timeLeftMs,
    _iewtult1.RoundScore? score,
  }) {
    return HostFrame(
      torches: torches ?? this.torches.map((e0) => e0.copyWith()).toList(),
      visibleClues:
          visibleClues ?? this.visibleClues.map((e0) => e0.copyWith()).toList(),
      timeLeftMs: timeLeftMs ?? this.timeLeftMs,
      score: score ?? this.score.copyWith(),
    );
  }
}

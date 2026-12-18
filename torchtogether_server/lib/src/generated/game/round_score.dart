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
import 'package:serverpod/serverpod.dart' as _is;

abstract class RoundScore
    implements _is.SerializableModel, _is.ProtocolSerialization {
  RoundScore._({
    required this.cluesFound,
    required this.totalClues,
    required this.points,
    required this.durationMs,
    required this.finished,
    required this.won,
  });

  factory RoundScore({
    required int cluesFound,
    required int totalClues,
    required int points,
    required int durationMs,
    required bool finished,
    required bool won,
  }) = _RoundScoreImpl;

  factory RoundScore.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoundScore(
      cluesFound: jsonSerialization['cluesFound'] as int,
      totalClues: jsonSerialization['totalClues'] as int,
      points: jsonSerialization['points'] as int,
      durationMs: jsonSerialization['durationMs'] as int,
      finished: _is.BoolJsonExtension.fromJson(jsonSerialization['finished']),
      won: _is.BoolJsonExtension.fromJson(jsonSerialization['won']),
    );
  }

  int cluesFound;

  int totalClues;

  int points;

  int durationMs;

  bool finished;

  bool won;

  /// Returns a shallow copy of this [RoundScore]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoundScore copyWith({
    int? cluesFound,
    int? totalClues,
    int? points,
    int? durationMs,
    bool? finished,
    bool? won,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoundScore',
      'cluesFound': cluesFound,
      'totalClues': totalClues,
      'points': points,
      'durationMs': durationMs,
      'finished': finished,
      'won': won,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoundScore',
      'cluesFound': cluesFound,
      'totalClues': totalClues,
      'points': points,
      'durationMs': durationMs,
      'finished': finished,
      'won': won,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _RoundScoreImpl extends RoundScore {
  _RoundScoreImpl({
    required int cluesFound,
    required int totalClues,
    required int points,
    required int durationMs,
    required bool finished,
    required bool won,
  }) : super._(
         cluesFound: cluesFound,
         totalClues: totalClues,
         points: points,
         durationMs: durationMs,
         finished: finished,
         won: won,
       );

  /// Returns a shallow copy of this [RoundScore]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoundScore copyWith({
    int? cluesFound,
    int? totalClues,
    int? points,
    int? durationMs,
    bool? finished,
    bool? won,
  }) {
    return RoundScore(
      cluesFound: cluesFound ?? this.cluesFound,
      totalClues: totalClues ?? this.totalClues,
      points: points ?? this.points,
      durationMs: durationMs ?? this.durationMs,
      finished: finished ?? this.finished,
      won: won ?? this.won,
    );
  }
}

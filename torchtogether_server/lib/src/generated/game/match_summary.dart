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
import 'package:torchtogether_server/src/generated/protocol.dart' as _ibcmqi2y;
import '../game/round_score.dart' as _iewtult1;

abstract class MatchSummary
    implements _is.SerializableModel, _is.ProtocolSerialization {
  MatchSummary._({
    required this.matchId,
    required this.finishedAt,
    required this.score,
  });

  factory MatchSummary({
    required int matchId,
    required DateTime finishedAt,
    required _iewtult1.RoundScore score,
  }) = _MatchSummaryImpl;

  factory MatchSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchSummary(
      matchId: jsonSerialization['matchId'] as int,
      finishedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['finishedAt'],
      ),
      score: _ibcmqi2y.Protocol().deserialize<_iewtult1.RoundScore>(
        jsonSerialization['score'],
      ),
    );
  }

  int matchId;

  DateTime finishedAt;

  _iewtult1.RoundScore score;

  /// Returns a shallow copy of this [MatchSummary]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MatchSummary copyWith({
    int? matchId,
    DateTime? finishedAt,
    _iewtult1.RoundScore? score,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchSummary',
      'matchId': matchId,
      'finishedAt': finishedAt.toJson(),
      'score': score.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchSummary',
      'matchId': matchId,
      'finishedAt': finishedAt.toJson(),
      'score': score.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _MatchSummaryImpl extends MatchSummary {
  _MatchSummaryImpl({
    required int matchId,
    required DateTime finishedAt,
    required _iewtult1.RoundScore score,
  }) : super._(
         matchId: matchId,
         finishedAt: finishedAt,
         score: score,
       );

  /// Returns a shallow copy of this [MatchSummary]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MatchSummary copyWith({
    int? matchId,
    DateTime? finishedAt,
    _iewtult1.RoundScore? score,
  }) {
    return MatchSummary(
      matchId: matchId ?? this.matchId,
      finishedAt: finishedAt ?? this.finishedAt,
      score: score ?? this.score.copyWith(),
    );
  }
}

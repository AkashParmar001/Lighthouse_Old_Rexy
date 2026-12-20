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

abstract class PlayerStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlayerStats._({
    required this.matches,
    required this.wins,
    required this.totalPoints,
    required this.cluesFound,
    this.bestTimeMs,
  });

  factory PlayerStats({
    required int matches,
    required int wins,
    required int totalPoints,
    required int cluesFound,
    int? bestTimeMs,
  }) = _PlayerStatsImpl;

  factory PlayerStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerStats(
      matches: jsonSerialization['matches'] as int,
      wins: jsonSerialization['wins'] as int,
      totalPoints: jsonSerialization['totalPoints'] as int,
      cluesFound: jsonSerialization['cluesFound'] as int,
      bestTimeMs: jsonSerialization['bestTimeMs'] as int?,
    );
  }

  int matches;

  int wins;

  int totalPoints;

  int cluesFound;

  int? bestTimeMs;

  /// Returns a shallow copy of this [PlayerStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlayerStats copyWith({
    int? matches,
    int? wins,
    int? totalPoints,
    int? cluesFound,
    int? bestTimeMs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerStats',
      'matches': matches,
      'wins': wins,
      'totalPoints': totalPoints,
      'cluesFound': cluesFound,
      if (bestTimeMs != null) 'bestTimeMs': bestTimeMs,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerStats',
      'matches': matches,
      'wins': wins,
      'totalPoints': totalPoints,
      'cluesFound': cluesFound,
      if (bestTimeMs != null) 'bestTimeMs': bestTimeMs,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlayerStatsImpl extends PlayerStats {
  _PlayerStatsImpl({
    required int matches,
    required int wins,
    required int totalPoints,
    required int cluesFound,
    int? bestTimeMs,
  }) : super._(
         matches: matches,
         wins: wins,
         totalPoints: totalPoints,
         cluesFound: cluesFound,
         bestTimeMs: bestTimeMs,
       );

  /// Returns a shallow copy of this [PlayerStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlayerStats copyWith({
    int? matches,
    int? wins,
    int? totalPoints,
    int? cluesFound,
    Object? bestTimeMs = _Undefined,
  }) {
    return PlayerStats(
      matches: matches ?? this.matches,
      wins: wins ?? this.wins,
      totalPoints: totalPoints ?? this.totalPoints,
      cluesFound: cluesFound ?? this.cluesFound,
      bestTimeMs: bestTimeMs is int? ? bestTimeMs : this.bestTimeMs,
    );
  }
}

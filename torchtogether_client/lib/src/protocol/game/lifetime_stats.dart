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

abstract class LifetimeStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LifetimeStats._({
    required this.matches,
    required this.wins,
    required this.totalPoints,
    required this.cluesFound,
    this.bestTimeMs,
    required this.contributions,
  });

  factory LifetimeStats({
    required int matches,
    required int wins,
    required int totalPoints,
    required int cluesFound,
    int? bestTimeMs,
    required int contributions,
  }) = _LifetimeStatsImpl;

  factory LifetimeStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return LifetimeStats(
      matches: jsonSerialization['matches'] as int,
      wins: jsonSerialization['wins'] as int,
      totalPoints: jsonSerialization['totalPoints'] as int,
      cluesFound: jsonSerialization['cluesFound'] as int,
      bestTimeMs: jsonSerialization['bestTimeMs'] as int?,
      contributions: jsonSerialization['contributions'] as int,
    );
  }

  int matches;

  int wins;

  int totalPoints;

  int cluesFound;

  int? bestTimeMs;

  int contributions;

  /// Returns a shallow copy of this [LifetimeStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LifetimeStats copyWith({
    int? matches,
    int? wins,
    int? totalPoints,
    int? cluesFound,
    int? bestTimeMs,
    int? contributions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LifetimeStats',
      'matches': matches,
      'wins': wins,
      'totalPoints': totalPoints,
      'cluesFound': cluesFound,
      if (bestTimeMs != null) 'bestTimeMs': bestTimeMs,
      'contributions': contributions,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LifetimeStats',
      'matches': matches,
      'wins': wins,
      'totalPoints': totalPoints,
      'cluesFound': cluesFound,
      if (bestTimeMs != null) 'bestTimeMs': bestTimeMs,
      'contributions': contributions,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LifetimeStatsImpl extends LifetimeStats {
  _LifetimeStatsImpl({
    required int matches,
    required int wins,
    required int totalPoints,
    required int cluesFound,
    int? bestTimeMs,
    required int contributions,
  }) : super._(
         matches: matches,
         wins: wins,
         totalPoints: totalPoints,
         cluesFound: cluesFound,
         bestTimeMs: bestTimeMs,
         contributions: contributions,
       );

  /// Returns a shallow copy of this [LifetimeStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LifetimeStats copyWith({
    int? matches,
    int? wins,
    int? totalPoints,
    int? cluesFound,
    Object? bestTimeMs = _Undefined,
    int? contributions,
  }) {
    return LifetimeStats(
      matches: matches ?? this.matches,
      wins: wins ?? this.wins,
      totalPoints: totalPoints ?? this.totalPoints,
      cluesFound: cluesFound ?? this.cluesFound,
      bestTimeMs: bestTimeMs is int? ? bestTimeMs : this.bestTimeMs,
      contributions: contributions ?? this.contributions,
    );
  }
}

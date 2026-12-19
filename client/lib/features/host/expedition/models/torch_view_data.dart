import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/expedition_constants.dart';
import '../../../../core/utilities/coordinate_mapper.dart';

/// Presentation-only data model representing a single player's torch on the
/// 16:9 big screen.
///
/// Decoupled from backend/Serverpod models so Member 1's host-frame stream
/// can be mapped into [TorchViewData] during integration.
@immutable
class TorchViewData {
  const TorchViewData({
    required this.playerId,
    required this.normalizedPosition,
    this.playerName,
    this.tintColor,
    this.radiusFactor = ExpeditionConstants.defaultTorchRadiusFactor,
    this.intensity = 1.0,
    this.isActive = true,
  });

  /// Unique identifier for the player owning this torch.
  final String playerId;

  /// Normalized scene position in `[0.0, 1.0]` for both axes.
  final Offset normalizedPosition;

  /// Optional player nickname or short identifier shown subtly near the beam.
  final String? playerName;

  /// Optional subtle player-specific tint blended into the underwater beam.
  final Color? tintColor;

  /// Beam radius expressed as a fraction of the 16:9 scene width.
  final double radiusFactor;

  /// Light intensity multiplier clamped to `[0.0, 1.0]`.
  final double intensity;

  /// Whether this torch should currently be rendered.
  final bool isActive;

  /// Returns `true` when [normalizedPosition] contains finite coordinates and
  /// [isActive] is `true`.
  bool get hasValidPosition =>
      isActive &&
      normalizedPosition.dx.isFinite &&
      normalizedPosition.dy.isFinite;

  /// Returns [normalizedPosition] clamped to `[0.0, 1.0]`.
  Offset get clampedPosition =>
      CoordinateMapper.clampNormalized(normalizedPosition);

  /// Returns [intensity] clamped to `[0.0, 1.0]`, guarding non-finite values.
  double get clampedIntensity =>
      intensity.isFinite ? intensity.clamp(0.0, 1.0) : 0.0;

  /// Returns [radiusFactor] clamped to a safe visual range `[0.03, 0.10]`.
  double get clampedRadiusFactor => radiusFactor.isFinite
      ? radiusFactor.clamp(0.03, 0.10)
      : ExpeditionConstants.defaultTorchRadiusFactor;
}

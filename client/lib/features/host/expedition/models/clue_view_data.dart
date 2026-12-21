import 'package:material_ui/material_ui.dart';

import '../../../../core/utilities/coordinate_mapper.dart';

/// Presentation state of an expedition clue.
enum CluePresentationState {
  /// Omitted from the in-world underwater scene.
  hidden,

  /// Present in the underwater scene underneath the darkness mask, revealed
  /// naturally when a player's torch circle illuminates its coordinates.
  undiscovered,

  /// Officially confirmed discovered by the backend: smoothly disappears from
  /// the underwater scene and is struck through in the left-side panel.
  discovered,
}

/// Presentation-only data model for an expedition clue shared between the
/// in-world [ClueLayer] and the left-side [ClueCollectionPanel].
///
/// Decoupled from backend/Serverpod models so Member 1's host-frame stream
/// can supply authoritative clue states using stable clue identifiers.
@immutable
class ClueViewData {
  const ClueViewData({
    required this.id,
    required this.title,
    required this.normalizedPosition,
    this.state = CluePresentationState.undiscovered,
    this.imageAssetPath,
    this.sizeFactor = 0.050,
  });

  /// Unique identifier linking the in-world relic and its panel name entry.
  final String id;

  /// Display name shown in the left-side discovery panel.
  final String title;

  /// Normalized scene position in `[0.0, 1.0]` for both axes.
  final Offset normalizedPosition;

  /// Externally supplied presentation state.
  final CluePresentationState state;

  /// Asset path to the processed transparent PNG relic.
  final String? imageAssetPath;

  /// In-world clue size expressed as a fraction of the 16:9 scene width.
  final double sizeFactor;

  bool get isHidden => state == CluePresentationState.hidden;
  bool get isUndiscovered => state == CluePresentationState.undiscovered;
  bool get isDiscovered => state == CluePresentationState.discovered;

  /// Returns `true` when [normalizedPosition] contains finite coordinates.
  bool get hasValidPosition =>
      normalizedPosition.dx.isFinite && normalizedPosition.dy.isFinite;

  /// Returns [normalizedPosition] clamped to `[0.0, 1.0]`.
  Offset get clampedPosition =>
      CoordinateMapper.clampNormalized(normalizedPosition);

  /// Returns [sizeFactor] clamped to a safe visual range `[0.03, 0.09]`.
  double get clampedSizeFactor =>
      sizeFactor.isFinite ? sizeFactor.clamp(0.03, 0.09) : 0.050;

  ClueViewData copyWith({
    String? id,
    String? title,
    Offset? normalizedPosition,
    CluePresentationState? state,
    String? imageAssetPath,
    double? sizeFactor,
  }) {
    return ClueViewData(
      id: id ?? this.id,
      title: title ?? this.title,
      normalizedPosition: normalizedPosition ?? this.normalizedPosition,
      state: state ?? this.state,
      imageAssetPath: imageAssetPath ?? this.imageAssetPath,
      sizeFactor: sizeFactor ?? this.sizeFactor,
    );
  }
}

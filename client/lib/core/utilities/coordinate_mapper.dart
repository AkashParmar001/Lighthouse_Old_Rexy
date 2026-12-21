import 'package:flutter/painting.dart';

import '../constants/expedition_constants.dart';

/// Utilities for mapping normalized `[0.0, 1.0]` coordinates to and from a
/// 16:9 expedition scene.
abstract final class CoordinateMapper {
  static bool _isValidSize(Size size) {
    return size.width.isFinite &&
        size.height.isFinite &&
        size.width > 0 &&
        size.height > 0;
  }

  static double _clampUnit(double value) {
    if (!value.isFinite) {
      return ExpeditionConstants.normalizedMin;
    }
    return value.clamp(
      ExpeditionConstants.normalizedMin,
      ExpeditionConstants.normalizedMax,
    );
  }

  /// Clamps [normalized] into `[0.0, 1.0]` on both axes, guarding against
  /// non-finite values.
  static Offset clampNormalized(Offset normalized) {
    return Offset(_clampUnit(normalized.dx), _clampUnit(normalized.dy));
  }

  /// Computes the largest centered 16:9 [Rect] that fits inside
  /// [containerSize].
  ///
  /// Returns [Rect.zero] if [containerSize] has non-positive or non-finite
  /// dimensions.
  static Rect computeSceneRect(Size containerSize) {
    if (!_isValidSize(containerSize)) {
      return Rect.zero;
    }

    final containerAspect = containerSize.width / containerSize.height;
    late final double sceneWidth;
    late final double sceneHeight;

    if (containerAspect > ExpeditionConstants.sceneAspectRatio) {
      sceneHeight = containerSize.height;
      sceneWidth = sceneHeight * ExpeditionConstants.sceneAspectRatio;
    } else {
      sceneWidth = containerSize.width;
      sceneHeight = sceneWidth / ExpeditionConstants.sceneAspectRatio;
    }

    final left = (containerSize.width - sceneWidth) / 2;
    final top = (containerSize.height - sceneHeight) / 2;
    return Rect.fromLTWH(left, top, sceneWidth, sceneHeight);
  }

  /// Converts a [normalized] position (`0.0–1.0`) into local coordinates for a
  /// scene of [sceneSize].
  ///
  /// Returns [Offset.zero] if [sceneSize] is invalid.
  static Offset toSceneOffset(Offset normalized, Size sceneSize) {
    if (!_isValidSize(sceneSize)) {
      return Offset.zero;
    }

    final clamped = clampNormalized(normalized);
    return Offset(clamped.dx * sceneSize.width, clamped.dy * sceneSize.height);
  }

  /// Converts a [normalized] position (`0.0–1.0`) into container coordinates
  /// inside [sceneRect].
  ///
  /// Returns [Offset.zero] if [sceneRect] has invalid dimensions.
  static Offset toSceneOffsetInRect(Offset normalized, Rect sceneRect) {
    if (!_isValidSize(sceneRect.size) ||
        !sceneRect.left.isFinite ||
        !sceneRect.top.isFinite) {
      return Offset.zero;
    }

    final local = toSceneOffset(normalized, sceneRect.size);
    return sceneRect.topLeft + local;
  }

  /// Converts a local [sceneOffset] on a scene of [sceneSize] back into
  /// clamped normalized coordinates (`0.0–1.0`).
  ///
  /// Returns [Offset.zero] if [sceneSize] is invalid or [sceneOffset] has
  /// non-finite components.
  static Offset toNormalizedOffset(Offset sceneOffset, Size sceneSize) {
    if (!_isValidSize(sceneSize) ||
        !sceneOffset.dx.isFinite ||
        !sceneOffset.dy.isFinite) {
      return Offset.zero;
    }

    return clampNormalized(
      Offset(
        sceneOffset.dx / sceneSize.width,
        sceneOffset.dy / sceneSize.height,
      ),
    );
  }

  /// Converts a [containerOffset] relative to [sceneRect] back into clamped
  /// normalized coordinates (`0.0–1.0`).
  static Offset toNormalizedOffsetInRect(
    Offset containerOffset,
    Rect sceneRect,
  ) {
    if (!_isValidSize(sceneRect.size) ||
        !sceneRect.left.isFinite ||
        !sceneRect.top.isFinite) {
      return Offset.zero;
    }

    return toNormalizedOffset(
      containerOffset - sceneRect.topLeft,
      sceneRect.size,
    );
  }
}

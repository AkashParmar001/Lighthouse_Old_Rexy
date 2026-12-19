import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utilities/coordinate_mapper.dart';
import '../models/torch_view_data.dart';

/// Canvas rendering helpers for a single player's underwater torch.
///
/// Renders a strict, clean circular reveal mask inside the darkness overlay
/// with zero light spill, halo, or bloom outside the circle boundary.
abstract final class TorchLight {
  /// Punches a strict, anti-aliased circular reveal mask onto an active
  /// `saveLayer` darkness buffer using [BlendMode.dstOut].
  ///
  /// The reveal is consistently opaque inside the circle and drops cleanly to
  /// zero at `radiusFactor * size.width` with no gradient extending beyond the
  /// circle boundary.
  static void paintRevealMask(
    Canvas canvas,
    Size size, {
    required Offset normalizedPosition,
    required double radiusFactor,
    required double intensity,
  }) {
    if (size.width <= 0 || size.height <= 0 || intensity <= 0) {
      return;
    }

    final center = CoordinateMapper.toSceneOffset(normalizedPosition, size);
    final baseRadius = size.width * radiusFactor;

    final revealPaint = Paint()
      ..isAntiAlias = true
      ..blendMode = BlendMode.dstOut
      ..shader = RadialGradient(
        colors: [
          Colors.black.withValues(alpha: intensity),
          Colors.black.withValues(alpha: intensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.92, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius));

    canvas.drawCircle(center, baseRadius, revealPaint);
  }

  /// Paints only the optional subtle player identifier below the reveal circle,
  /// without adding any glow, halo, border, or light spill.
  static void paintPlayerIdentifier(
    Canvas canvas,
    Size size, {
    required TorchViewData torch,
    required Offset normalizedPosition,
  }) {
    if (size.width <= 0 || size.height <= 0 || torch.clampedIntensity <= 0) {
      return;
    }

    final name = torch.playerName?.trim();
    if (name == null || name.isEmpty) {
      return;
    }

    final center = CoordinateMapper.toSceneOffset(normalizedPosition, size);
    final baseRadius = size.width * torch.clampedRadiusFactor;
    final identifierColor = torch.tintColor ?? AppColors.softAqua;

    final textPainter = TextPainter(
      text: TextSpan(
        text: name,
        style: AppTypography.smallLabel.copyWith(
          color: AppColors.warmIvory.withValues(alpha: 0.78),
          fontSize: (size.width * 0.009).clamp(10.0, 12.0),
          shadows: [
            Shadow(
              color: AppColors.deepOcean.withValues(alpha: 0.95),
              blurRadius: 4,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: baseRadius * 2.5);

    final labelY = (center.dy + baseRadius + 6).clamp(
      0.0,
      size.height - textPainter.height - 4,
    );
    final labelX = (center.dx - textPainter.width / 2).clamp(
      4.0,
      size.width - textPainter.width - 4,
    );

    final dotRadius = (size.width * 0.0028).clamp(2.5, 3.8);
    canvas.drawCircle(
      Offset(labelX - dotRadius * 2.2, labelY + textPainter.height / 2),
      dotRadius,
      Paint()..color = identifierColor.withValues(alpha: 0.85),
    );

    textPainter.paint(canvas, Offset(labelX, labelY));
  }
}

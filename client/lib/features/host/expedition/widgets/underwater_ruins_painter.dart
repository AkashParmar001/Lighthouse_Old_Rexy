import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Paints the multi-layered ancient underwater civilization environment.
///
/// Designed to be cached inside a [RepaintBoundary] so complex stone
/// silhouettes, arches, pillars, and depth haze are only rasterized when the
/// 16:9 scene size changes.
class UnderwaterRuinsPainter extends CustomPainter {
  const UnderwaterRuinsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _paintWaterDepthBackground(canvas, size);
    _paintDistantCitySilhouettes(canvas, size);
    _paintDistanceHaze(canvas, size, topY: 0.25, bottomY: 0.78, alpha: 0.42);
    _paintMidgroundArchesAndBuildings(canvas, size);
    _paintDistanceHaze(canvas, size, topY: 0.45, bottomY: 0.90, alpha: 0.26);
    _paintSeabedAndCentralPathway(canvas, size);
    _paintForegroundPillars(canvas, size);
    _paintForegroundVignette(canvas, size);
  }

  void _paintWaterDepthBackground(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(AppColors.seaGreen, AppColors.darkTeal, 0.55)!,
          AppColors.darkTeal,
          Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.75)!,
          AppColors.deepOcean,
        ],
        stops: const [0.0, 0.30, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Upper surface light bloom entering the water column.
    final bloomCenter = Offset(size.width * 0.50, size.height * 0.04);
    final bloomPaint = Paint()
      ..shader =
          RadialGradient(
            center: Alignment.center,
            radius: 0.85,
            colors: [
              AppColors.softAqua.withValues(alpha: 0.18),
              AppColors.seaGreen.withValues(alpha: 0.10),
              AppColors.deepOcean.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(
            Rect.fromCircle(center: bloomCenter, radius: size.width * 0.55),
          );
    canvas.drawRect(rect, bloomPaint);
  }

  void _paintDistantCitySilhouettes(Canvas canvas, Size size) {
    final farColor = Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.42)!;
    final farPaint = Paint()..color = farColor;

    // Distant stepped temple silhouette on left.
    final leftTemple = Path()
      ..moveTo(size.width * 0.08, size.height * 0.72)
      ..lineTo(size.width * 0.08, size.height * 0.48)
      ..lineTo(size.width * 0.12, size.height * 0.48)
      ..lineTo(size.width * 0.12, size.height * 0.42)
      ..lineTo(size.width * 0.16, size.height * 0.42)
      ..lineTo(size.width * 0.19, size.height * 0.37)
      ..lineTo(size.width * 0.22, size.height * 0.42)
      ..lineTo(size.width * 0.26, size.height * 0.42)
      ..lineTo(size.width * 0.26, size.height * 0.51)
      ..lineTo(size.width * 0.30, size.height * 0.51)
      ..lineTo(size.width * 0.30, size.height * 0.72)
      ..close();
    canvas.drawPath(leftTemple, farPaint);

    // Distant submerged aqueduct / broken colonnade spanning center-left to center-right.
    final aqueduct = Path()
      ..moveTo(size.width * 0.28, size.height * 0.68)
      ..lineTo(size.width * 0.28, size.height * 0.46)
      ..lineTo(size.width * 0.44, size.height * 0.44)
      ..lineTo(size.width * 0.46, size.height * 0.49)
      ..lineTo(size.width * 0.46, size.height * 0.68)
      ..close();
    canvas.drawPath(aqueduct, farPaint);

    // Distant ruined dome & obelisk on right.
    final rightCity = Path()
      ..moveTo(size.width * 0.66, size.height * 0.72)
      ..lineTo(size.width * 0.66, size.height * 0.47)
      ..lineTo(size.width * 0.71, size.height * 0.47)
      ..lineTo(size.width * 0.73, size.height * 0.39)
      ..lineTo(size.width * 0.745, size.height * 0.35)
      ..lineTo(size.width * 0.76, size.height * 0.39)
      ..lineTo(size.width * 0.78, size.height * 0.47)
      ..lineTo(size.width * 0.85, size.height * 0.47)
      ..lineTo(size.width * 0.88, size.height * 0.41)
      ..lineTo(size.width * 0.92, size.height * 0.43)
      ..lineTo(size.width * 0.92, size.height * 0.72)
      ..close();
    canvas.drawPath(rightCity, farPaint);

    // Subtle distant arch cutouts using deeper water tone.
    final cutoutPaint = Paint()
      ..color = Color.lerp(AppColors.seaGreen, AppColors.darkTeal, 0.72)!;
    for (final cx in [0.33, 0.38, 0.42]) {
      final archRect = Rect.fromCenter(
        center: Offset(size.width * cx, size.height * 0.56),
        width: size.width * 0.026,
        height: size.height * 0.11,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          archRect,
          topLeft: Radius.circular(size.width * 0.013),
          topRight: Radius.circular(size.width * 0.013),
        ),
        cutoutPaint,
      );
    }
  }

  void _paintDistanceHaze(
    Canvas canvas,
    Size size, {
    required double topY,
    required double bottomY,
    required double alpha,
  }) {
    final rect = Rect.fromLTRB(
      0,
      size.height * topY,
      size.width,
      size.height * bottomY,
    );
    final hazePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.darkTeal.withValues(alpha: 0.0),
          AppColors.darkTeal.withValues(alpha: alpha),
          AppColors.deepOcean.withValues(alpha: alpha * 0.8),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, hazePaint);
  }

  void _paintMidgroundArchesAndBuildings(Canvas canvas, Size size) {
    final stoneBase = Color.lerp(
      AppColors.darkTeal,
      AppColors.deepOcean,
      0.58,
    )!;
    final stoneShadow = Color.lerp(
      AppColors.darkTeal,
      AppColors.deepOcean,
      0.80,
    )!;
    final stoneHighlight = AppColors.seaGreen.withValues(alpha: 0.38);

    // Left ruined sanctuary building & side arch.
    _drawRuinedBuildingWing(
      canvas,
      size,
      leftX: 0.11,
      rightX: 0.31,
      topY: 0.33,
      bottomY: 0.74,
      baseColor: stoneBase,
      highlightColor: stoneHighlight,
      isLeft: true,
    );

    // Right ruined sanctuary building & side arch.
    _drawRuinedBuildingWing(
      canvas,
      size,
      leftX: 0.69,
      rightX: 0.89,
      topY: 0.35,
      bottomY: 0.74,
      baseColor: stoneBase,
      highlightColor: stoneHighlight,
      isLeft: false,
    );

    // Grand central ruined archway framing the expedition focal area.
    _drawGrandCentralArch(
      canvas,
      size,
      stoneBase: stoneBase,
      stoneShadow: stoneShadow,
      stoneHighlight: stoneHighlight,
    );
  }

  void _drawRuinedBuildingWing(
    Canvas canvas,
    Size size, {
    required double leftX,
    required double rightX,
    required double topY,
    required double bottomY,
    required Color baseColor,
    required Color highlightColor,
    required bool isLeft,
  }) {
    final left = size.width * leftX;
    final right = size.width * rightX;
    final top = size.height * topY;
    final bottom = size.height * bottomY;
    final w = right - left;

    // Broken stepped roofline.
    final body = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top + 18);
    if (isLeft) {
      body
        ..lineTo(left + w * 0.25, top + 18)
        ..lineTo(left + w * 0.28, top)
        ..lineTo(left + w * 0.72, top + 6)
        ..lineTo(left + w * 0.75, top + 24)
        ..lineTo(right, top + 28);
    } else {
      body
        ..lineTo(left + w * 0.22, top + 26)
        ..lineTo(left + w * 0.28, top + 4)
        ..lineTo(left + w * 0.68, top)
        ..lineTo(left + w * 0.74, top + 20)
        ..lineTo(right, top + 16);
    }
    body
      ..lineTo(right, bottom)
      ..close();

    canvas.drawPath(body, Paint()..color = baseColor);

    // Subtle top rim-light on broken cornice.
    final rimPaint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(left + w * 0.26, top + 4),
      Offset(left + w * 0.72, top + 6),
      rimPaint,
    );

    // Recessed side arch opening.
    final archWidth = w * 0.42;
    final archHeight = (bottom - top) * 0.56;
    final archCenterX = left + w * 0.5;
    final archRect = Rect.fromLTWH(
      archCenterX - archWidth / 2,
      bottom - archHeight,
      archWidth,
      archHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        archRect,
        topLeft: Radius.circular(archWidth / 2),
        topRight: Radius.circular(archWidth / 2),
      ),
      Paint()..color = AppColors.deepOcean.withValues(alpha: 0.78),
    );

    // Horizontal masonry joint lines.
    final jointPaint = Paint()
      ..color = AppColors.deepOcean.withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    for (var i = 1; i <= 4; i++) {
      final y = top + (bottom - top) * (i * 0.18);
      canvas.drawLine(Offset(left + 4, y), Offset(right - 4, y), jointPaint);
    }
  }

  void _drawGrandCentralArch(
    Canvas canvas,
    Size size, {
    required Color stoneBase,
    required Color stoneShadow,
    required Color stoneHighlight,
  }) {
    final centerX = size.width * 0.50;
    final outerHalfW = size.width * 0.19;
    final innerHalfW = size.width * 0.132;
    final baseLineY = size.height * 0.69;
    final springY = size.height * 0.44;
    final crownY = size.height * 0.23;

    // Outer arch silhouette with weathered broken top-right corner.
    final outerPath = Path()
      ..moveTo(centerX - outerHalfW, baseLineY)
      ..lineTo(centerX - outerHalfW, springY)
      ..quadraticBezierTo(centerX - outerHalfW, crownY, centerX, crownY)
      ..quadraticBezierTo(
        centerX + outerHalfW * 0.85,
        crownY + 4,
        centerX + outerHalfW,
        springY + 10,
      )
      ..lineTo(centerX + outerHalfW, baseLineY)
      ..close();

    // Inner arch opening path.
    final innerPath = Path()
      ..moveTo(centerX - innerHalfW, baseLineY)
      ..lineTo(centerX - innerHalfW, springY + 6)
      ..quadraticBezierTo(
        centerX - innerHalfW,
        crownY + size.height * 0.065,
        centerX,
        crownY + size.height * 0.065,
      )
      ..quadraticBezierTo(
        centerX + innerHalfW,
        crownY + size.height * 0.065,
        centerX + innerHalfW,
        springY + 6,
      )
      ..lineTo(centerX + innerHalfW, baseLineY)
      ..close();

    // Subtract inner opening so background water depth shows cleanly through.
    final archRing = Path.combine(
      PathOperation.difference,
      outerPath,
      innerPath,
    );

    final archPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(stoneBase, AppColors.seaGreen, 0.22)!,
              stoneBase,
              stoneShadow,
            ],
          ).createShader(
            Rect.fromLTRB(
              centerX - outerHalfW,
              crownY,
              centerX + outerHalfW,
              baseLineY,
            ),
          );
    canvas.drawPath(archRing, archPaint);

    // Subtle inner rim highlight & voussoir stone joints.
    final innerRim = Paint()
      ..color = stoneHighlight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(innerPath, innerRim);

    final jointPaint = Paint()
      ..color = AppColors.deepOcean.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;

    final archCenter = Offset(centerX, springY + 6);
    for (var i = 1; i < 9; i++) {
      final angle = math.pi + (math.pi * i / 9);
      final p1 = Offset(
        archCenter.dx + math.cos(angle) * innerHalfW,
        archCenter.dy + math.sin(angle) * (springY - crownY - 12),
      );
      final p2 = Offset(
        archCenter.dx + math.cos(angle) * outerHalfW,
        archCenter.dy + math.sin(angle) * (springY - crownY + 14),
      );
      canvas.drawLine(p1, p2, jointPaint);
    }
  }

  void _paintSeabedAndCentralPathway(Canvas canvas, Size size) {
    // Undulating dark seabed floor.
    final seabedPath = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.67,
        size.width * 0.50,
        size.height * 0.69,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.71,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final seabedPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.72)!,
              AppColors.deepOcean,
            ],
          ).createShader(
            Rect.fromLTRB(0, size.height * 0.67, size.width, size.height),
          );
    canvas.drawPath(seabedPath, seabedPaint);

    // Perspective stone pathway leading from foreground to central archway.
    final pathway = Path()
      ..moveTo(size.width * 0.37, size.height * 0.69)
      ..lineTo(size.width * 0.63, size.height * 0.69)
      ..lineTo(size.width * 0.77, size.height)
      ..lineTo(size.width * 0.23, size.height)
      ..close();

    final pathwayPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.darkTeal.withValues(alpha: 0.60),
              Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.65)!,
              AppColors.deepOcean,
            ],
          ).createShader(
            Rect.fromLTRB(0, size.height * 0.69, size.width, size.height),
          );
    canvas.drawPath(pathway, pathwayPaint);

    // Central sunken stone dais (clear focal zone for future clues & torches).
    final daisCenter = Offset(size.width * 0.50, size.height * 0.78);
    final daisOuter = Rect.fromCenter(
      center: daisCenter,
      width: size.width * 0.26,
      height: size.height * 0.085,
    );
    final daisInner = Rect.fromCenter(
      center: daisCenter,
      width: size.width * 0.18,
      height: size.height * 0.055,
    );

    canvas.drawOval(
      daisOuter,
      Paint()
        ..color = Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.45)!,
    );
    canvas.drawOval(
      daisOuter,
      Paint()
        ..color = AppColors.mutedGold.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawOval(
      daisInner,
      Paint()
        ..color = AppColors.softAqua.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Flagstone seam lines across the pathway.
    final seamPaint = Paint()
      ..color = AppColors.deepOcean.withValues(alpha: 0.65)
      ..strokeWidth = 1.4;
    for (final rowY in [0.73, 0.80, 0.88, 0.95]) {
      final t = (rowY - 0.69) / 0.31;
      final leftX = size.width * (0.37 - t * 0.14);
      final rightX = size.width * (0.63 + t * 0.14);
      canvas.drawLine(
        Offset(leftX, size.height * rowY),
        Offset(rightX, size.height * rowY),
        seamPaint,
      );
    }

    // Scattered fallen stone blocks along left and right edges of pathway.
    _drawFallenStone(
      canvas,
      Rect.fromLTWH(
        size.width * 0.19,
        size.height * 0.83,
        size.width * 0.075,
        size.height * 0.045,
      ),
      angle: -0.14,
    );
    _drawFallenStone(
      canvas,
      Rect.fromLTWH(
        size.width * 0.74,
        size.height * 0.81,
        size.width * 0.08,
        size.height * 0.048,
      ),
      angle: 0.12,
    );
    _drawFallenStone(
      canvas,
      Rect.fromLTWH(
        size.width * 0.27,
        size.height * 0.74,
        size.width * 0.045,
        size.height * 0.028,
      ),
      angle: 0.08,
    );
  }

  void _drawFallenStone(Canvas canvas, Rect rect, {required double angle}) {
    canvas.save();
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate(angle);
    final localRect = Rect.fromCenter(
      center: Offset.zero,
      width: rect.width,
      height: rect.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(localRect, const Radius.circular(3)),
      Paint()
        ..color = Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.72)!,
    );
    canvas.drawLine(
      localRect.topLeft + const Offset(2, 1),
      localRect.topRight - const Offset(2, -1),
      Paint()
        ..color = AppColors.seaGreen.withValues(alpha: 0.25)
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }

  void _paintForegroundPillars(Canvas canvas, Size size) {
    _drawMassivePillar(canvas, size, isLeft: true);
    _drawMassivePillar(canvas, size, isLeft: false);
  }

  void _drawMassivePillar(Canvas canvas, Size size, {required bool isLeft}) {
    final pillarW = size.width * 0.095;
    final left = isLeft
        ? size.width * 0.022
        : size.width * (1.0 - 0.022) - pillarW;
    final right = left + pillarW;
    final top = size.height * 0.04;
    final bottom = size.height * 0.98;

    // Stepped stone base plinth.
    final plinthRect = Rect.fromLTWH(
      left - pillarW * 0.14,
      bottom - size.height * 0.09,
      pillarW * 1.28,
      size.height * 0.09,
    );
    canvas.drawRect(
      plinthRect,
      Paint()
        ..color = Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.82)!,
    );

    // Main fluted stone shaft with chipped silhouette.
    final shaftRect = Rect.fromLTRB(
      left,
      top + size.height * 0.08,
      right,
      plinthRect.top,
    );
    final shaftPaint = Paint()
      ..shader = LinearGradient(
        begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
        end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
        colors: [
          AppColors.deepOcean,
          Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.68)!,
          Color.lerp(AppColors.darkTeal, AppColors.seaGreen, 0.22)!,
        ],
        stops: const [0.0, 0.62, 1.0],
      ).createShader(shaftRect);
    canvas.drawRect(shaftRect, shaftPaint);

    // Vertical fluting grooves.
    final flutePaint = Paint()
      ..color = AppColors.deepOcean.withValues(alpha: 0.45)
      ..strokeWidth = 1.4;
    for (var i = 1; i <= 3; i++) {
      final x = left + pillarW * (i * 0.25);
      canvas.drawLine(
        Offset(x, shaftRect.top + 6),
        Offset(x, shaftRect.bottom - 6),
        flutePaint,
      );
    }

    // Horizontal stone drum seams.
    final drumPaint = Paint()
      ..color = AppColors.deepOcean.withValues(alpha: 0.60)
      ..strokeWidth = 1.6;
    for (final frac in [0.24, 0.46, 0.68, 0.86]) {
      final y = shaftRect.top + shaftRect.height * frac;
      canvas.drawLine(Offset(left, y), Offset(right, y), drumPaint);
    }

    // Ornate stepped capital at top.
    final capitalRect = Rect.fromLTWH(
      left - pillarW * 0.16,
      top,
      pillarW * 1.32,
      size.height * 0.085,
    );
    canvas.drawRect(
      capitalRect,
      Paint()
        ..color = Color.lerp(AppColors.darkTeal, AppColors.deepOcean, 0.72)!,
    );

    // Restrained muted-gold inlay line on capital.
    canvas.drawLine(
      Offset(capitalRect.left + 6, capitalRect.bottom - 6),
      Offset(capitalRect.right - 6, capitalRect.bottom - 6),
      Paint()
        ..color = AppColors.mutedGold.withValues(alpha: 0.24)
        ..strokeWidth = 1.3,
    );

    // Inner-facing turquoise rim light from the central light rays.
    final innerEdgeX = isLeft ? right : left;
    canvas.drawLine(
      Offset(innerEdgeX, shaftRect.top),
      Offset(innerEdgeX, shaftRect.bottom),
      Paint()
        ..color = AppColors.softAqua.withValues(alpha: 0.22)
        ..strokeWidth = 1.8,
    );
  }

  void _paintForegroundVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.05),
        radius: 0.92,
        colors: [
          AppColors.deepOcean.withValues(alpha: 0.0),
          AppColors.deepOcean.withValues(alpha: 0.18),
          AppColors.deepOcean.withValues(alpha: 0.68),
        ],
        stops: const [0.45, 0.76, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, vignettePaint);
  }

  @override
  bool shouldRepaint(covariant UnderwaterRuinsPainter oldDelegate) => false;
}

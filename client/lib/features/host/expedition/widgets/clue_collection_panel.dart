import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../models/clue_view_data.dart';

/// Royal antique parchment banner on the left side of the 16:9 scene
/// displaying text-only clue names, antique-gold numbering, and
/// server-confirmed discovery strikethroughs.
class ClueCollectionPanel extends StatelessWidget {
  const ClueCollectionPanel({
    super.key,
    required this.clues,
    this.heading = 'THE ANCIENT RELICS',
    this.subtitle = 'TEMPLE DISCOVERY RECORD',
  });

  /// Ordered list of all clues in the current expedition.
  final List<ClueViewData> clues;

  /// Main banner heading.
  final String heading;

  /// Secondary banner subtitle.
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    if (clues.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final sceneWidth = constraints.maxWidth;
        final sceneHeight = constraints.maxHeight;
        if (sceneWidth <= 0 || sceneHeight <= 0) {
          return const SizedBox.shrink();
        }

        // Compact width on far-left so clues at x >= 0.22 stay unobstructed.
        final panelWidth = (sceneWidth * 0.172).clamp(160.0, 216.0);
        final maxPanelHeight = (sceneHeight - 24.0).clamp(
          220.0,
          sceneHeight * 0.88,
        );

        return Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: SizedBox(
              width: panelWidth,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxPanelHeight),
                child: CustomPaint(
                  painter: const _RoyalParchmentBannerPainter(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18.0, 22.0, 18.0, 32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _RoyalCrestHeader(heading: heading, subtitle: subtitle),
                        const SizedBox(height: 8.0),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < clues.length; i++) ...[
                                  if (i > 0)
                                    Container(
                                      height: 1.0,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4.0,
                                      ),
                                      color: _BannerPalette.sepiaDivider,
                                    ),
                                  _ParchmentRelicRow(
                                    key: ValueKey<String>(clues[i].id),
                                    index: i + 1,
                                    clue: clues[i],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

abstract final class _BannerPalette {
  static const Color parchmentLight = Color(0xFFEBD7B0);
  static const Color parchmentMid = Color(0xFFD5B784);
  static const Color parchmentEdge = Color(0xFF9E7949);
  static const Color royalCrimson = Color(0xFF63211B);
  static const Color darkInk = Color(0xFF2B1B10);
  static const Color mutedInk = Color(0xFF6C5540);
  static const Color antiqueGold = Color(0xFF8C692C);
  static const Color brightGold = Color(0xFFCBB17A);
  static final Color sepiaDivider = darkInk.withValues(alpha: 0.18);
}

class _RoyalCrestHeader extends StatelessWidget {
  const _RoyalCrestHeader({required this.heading, required this.subtitle});

  final String heading;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 38,
          height: 34,
          child: CustomPaint(painter: _RoyalShieldCrestPainter()),
        ),
        const SizedBox(height: 4),
        Text(
          heading,
          textAlign: TextAlign.center,
          style: AppTypography.smallLabel.copyWith(
            color: _BannerPalette.darkInk,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.15,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTypography.smallLabel.copyWith(
            color: _BannerPalette.royalCrimson,
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1.0,
                color: _BannerPalette.antiqueGold.withValues(alpha: 0.65),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 4.5,
                  height: 4.5,
                  color: _BannerPalette.antiqueGold,
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1.0,
                color: _BannerPalette.antiqueGold.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ParchmentRelicRow extends StatelessWidget {
  const _ParchmentRelicRow({
    super.key,
    required this.index,
    required this.clue,
  });

  final int index;
  final ClueViewData clue;

  @override
  Widget build(BuildContext context) {
    final isDiscovered = clue.isDiscovered;
    final numberText = index.toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.5),
      child: Row(
        children: [
          Text(
            numberText,
            style: AppTypography.smallLabel.copyWith(
              color: isDiscovered
                  ? _BannerPalette.mutedInk.withValues(alpha: 0.65)
                  : _BannerPalette.antiqueGold,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(width: 7.0),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              style: AppTypography.supporting.copyWith(
                color: isDiscovered
                    ? _BannerPalette.mutedInk
                    : _BannerPalette.darkInk,
                fontSize: 12.0,
                fontWeight: isDiscovered ? FontWeight.w400 : FontWeight.w600,
                decoration: isDiscovered
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: _BannerPalette.royalCrimson.withValues(
                  alpha: 0.85,
                ),
                decorationThickness: 1.8,
              ),
              child: Text(
                clue.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: isDiscovered ? 1.0 : 0.0,
            child: Padding(
              padding: const EdgeInsets.only(left: 4.0),
              child: Icon(
                Icons.check_rounded,
                size: 13,
                color: _BannerPalette.royalCrimson.withValues(alpha: 0.90),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the royal hanging parchment banner silhouette, golden rod, side
/// ribbons, aged parchment texture, and pointed heraldic tail.
class _RoyalParchmentBannerPainter extends CustomPainter {
  const _RoyalParchmentBannerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const rodY = 10.0;
    const insetX = 10.0;
    final bannerLeft = insetX;
    final bannerRight = w - insetX;
    final bodyBottom = h - 22.0;

    // 1. Soft drop shadow behind banner for depth over the underwater scene.
    final bannerPath = Path()
      ..moveTo(bannerLeft, rodY + 2)
      ..lineTo(bannerRight, rodY + 2)
      ..lineTo(bannerRight, bodyBottom)
      ..lineTo(bannerRight - 10, bodyBottom + 8)
      ..lineTo(w * 0.50, h - 2)
      ..lineTo(bannerLeft + 10, bodyBottom + 8)
      ..lineTo(bannerLeft, bodyBottom)
      ..close();

    canvas.drawShadow(
      bannerPath,
      AppColors.deepOcean.withValues(alpha: 0.85),
      10.0,
      true,
    );

    // 2. Crimson royal backing border peeking behind tattered edges.
    final backingPath = Path()
      ..moveTo(bannerLeft - 2.5, rodY + 2)
      ..lineTo(bannerRight + 2.5, rodY + 2)
      ..lineTo(bannerRight + 2.5, bodyBottom + 2)
      ..lineTo(w * 0.50, h)
      ..lineTo(bannerLeft - 2.5, bodyBottom + 2)
      ..close();
    canvas.drawPath(backingPath, Paint()..color = _BannerPalette.royalCrimson);

    // 3. Aged parchment fill with warm center & weathered edges.
    final parchmentPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.05),
        radius: 0.95,
        colors: const [
          _BannerPalette.parchmentLight,
          _BannerPalette.parchmentMid,
          _BannerPalette.parchmentEdge,
        ],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(bannerPath, parchmentPaint);

    // 4. Subtle aged-paper grain speckles.
    final rng = math.Random(42);
    final grainPaint = Paint();
    for (var i = 0; i < 45; i++) {
      final gx = bannerLeft + 6 + rng.nextDouble() * (w - insetX * 2 - 12);
      final gy = rodY + 12 + rng.nextDouble() * (bodyBottom - rodY - 16);
      grainPaint.color = _BannerPalette.darkInk.withValues(
        alpha: 0.03 + rng.nextDouble() * 0.04,
      );
      canvas.drawCircle(
        Offset(gx, gy),
        0.7 + rng.nextDouble() * 1.1,
        grainPaint,
      );
    }

    // 5. Inner ornamental gold & crimson border line.
    final innerBorder = Path()
      ..moveTo(bannerLeft + 5, rodY + 7)
      ..lineTo(bannerRight - 5, rodY + 7)
      ..lineTo(bannerRight - 5, bodyBottom - 3)
      ..lineTo(w * 0.50, h - 8)
      ..lineTo(bannerLeft + 5, bodyBottom - 3)
      ..close();
    canvas.drawPath(
      innerBorder,
      Paint()
        ..color = _BannerPalette.antiqueGold.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 6. Side hanging ribbons.
    final ribbonPaint = Paint()..color = _BannerPalette.parchmentEdge;
    canvas.drawPath(
      Path()
        ..moveTo(bannerLeft - 4, rodY + 4)
        ..lineTo(bannerLeft - 1, rodY + 4)
        ..lineTo(bannerLeft - 2, rodY + 46)
        ..lineTo(bannerLeft - 6, rodY + 42)
        ..close(),
      ribbonPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(bannerRight + 1, rodY + 4)
        ..lineTo(bannerRight + 4, rodY + 4)
        ..lineTo(bannerRight + 6, rodY + 42)
        ..lineTo(bannerRight + 2, rodY + 46)
        ..close(),
      ribbonPaint,
    );

    // 7. Top carved golden banner rod with ornamental finials.
    final rodRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bannerLeft - 4, rodY - 4, w - (insetX - 4) * 2, 8.0),
      const Radius.circular(4.0),
    );
    final rodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _BannerPalette.brightGold,
          _BannerPalette.antiqueGold,
          _BannerPalette.darkInk,
        ],
      ).createShader(rodRect.outerRect);
    canvas.drawRRect(rodRect, rodPaint);

    // Left & right carved finial tips.
    final finialPaint = Paint()..color = _BannerPalette.brightGold;
    canvas.drawCircle(Offset(bannerLeft - 6, rodY), 4.2, finialPaint);
    canvas.drawCircle(Offset(bannerRight + 6, rodY), 4.2, finialPaint);
  }

  @override
  bool shouldRepaint(covariant _RoyalParchmentBannerPainter oldDelegate) =>
      false;
}

/// Paints the royal shield & trident crest at the top of the parchment banner.
class _RoyalShieldCrestPainter extends CustomPainter {
  const _RoyalShieldCrestPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final shield = Path()
      ..moveTo(cx - w * 0.34, h * 0.14)
      ..lineTo(cx + w * 0.34, h * 0.14)
      ..lineTo(cx + w * 0.30, h * 0.56)
      ..quadraticBezierTo(cx, h * 0.94, cx, h * 0.94)
      ..quadraticBezierTo(cx, h * 0.94, cx - w * 0.30, h * 0.56)
      ..close();

    canvas.drawPath(shield, Paint()..color = AppColors.darkTeal);
    canvas.drawPath(
      shield,
      Paint()
        ..color = _BannerPalette.antiqueGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Trident emblem inside the crest.
    final tridentPaint = Paint()
      ..color = _BannerPalette.brightGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(cx, h * 0.24), Offset(cx, h * 0.78), tridentPaint);
    canvas.drawPath(
      Path()
        ..moveTo(cx - w * 0.14, h * 0.30)
        ..lineTo(cx - w * 0.14, h * 0.44)
        ..lineTo(cx + w * 0.14, h * 0.44)
        ..lineTo(cx + w * 0.14, h * 0.30),
      tridentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RoyalShieldCrestPainter oldDelegate) => false;
}

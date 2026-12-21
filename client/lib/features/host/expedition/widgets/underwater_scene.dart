import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utilities/coordinate_mapper.dart';
import 'torch_layer.dart';
import 'underwater_ruins_painter.dart';

/// Reusable 16:9 underwater expedition stage for Torch Together.
///
/// Separates rendering into five explicit layers:
/// 1. Background artwork / ancient underwater ruins layer (cached in a
///    [RepaintBoundary]).
/// 2. Atmospheric effects layer (turquoise light rays, subtle central
///    caustic shimmer, and drifting underwater particles).
/// 3. Future torch layer slot.
/// 4. Future clue layer slot.
/// 5. Future HUD layer slot.
class UnderwaterScene extends StatefulWidget {
  const UnderwaterScene({
    super.key,
    this.backgroundAssetPath = defaultBackgroundAssetPath,
    this.showAtmosphere = true,
    this.torchLayer,
    this.clueLayer,
    this.hudLayer,
  });

  /// Default 16:9 underwater ancient-library gameplay background asset.
  static const String defaultBackgroundAssetPath =
      'assets/images/environment/underwater_library.png';

  /// Asset path to the 16:9 underwater city background.
  ///
  /// Defaults to [defaultBackgroundAssetPath]. Falls back to
  /// [UnderwaterRuinsPainter] if `null` or if loading fails.
  final String? backgroundAssetPath;

  /// Whether to render subtle underwater light rays, caustics, and particles.
  final bool showAtmosphere;

  /// Slot for the future player torch rendering layer (normalized 0.0–1.0).
  final Widget? torchLayer;

  /// Slot for the future server-authorized clue rendering layer.
  final Widget? clueLayer;

  /// Slot for the future expedition HUD overlay.
  final Widget? hudLayer;

  @override
  State<UnderwaterScene> createState() => _UnderwaterSceneState();
}

class _UnderwaterSceneState extends State<UnderwaterScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _atmosphereController;

  @override
  void initState() {
    super.initState();
    _atmosphereController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _atmosphereController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.deepOcean,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sceneRect = CoordinateMapper.computeSceneRect(
            constraints.biggest,
          );
          if (sceneRect.isEmpty) {
            return const SizedBox.shrink();
          }

          return Center(
            child: SizedBox(
              width: sceneRect.width,
              height: sceneRect.height,
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Ancient underwater background layer (cached)
                    RepaintBoundary(
                      child: _EnvironmentLayer(
                        assetPath: widget.backgroundAssetPath,
                      ),
                    ),

                    // 2. In-world clue objects (naturally revealed by torches)
                    widget.clueLayer ?? const SizedBox.shrink(),

                    // 3. Dark underwater overlay & circular torch reveal masks
                    widget.torchLayer ?? const TorchLayer(torches: []),

                    // 4. Ambient underwater particles
                    if (widget.showAtmosphere)
                      RepaintBoundary(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _atmosphereController,
                            builder: (context, _) {
                              return CustomPaint(
                                painter: _AtmosphericEffectsPainter(
                                  progress: _atmosphereController.value,
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                    // 5. Left-side discovery journal / HUD layer
                    widget.hudLayer ?? const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EnvironmentLayer extends StatelessWidget {
  const _EnvironmentLayer({this.assetPath});

  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    if (path == null || path.isEmpty) {
      return const CustomPaint(painter: UnderwaterRuinsPainter());
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) {
        return const CustomPaint(painter: UnderwaterRuinsPainter());
      },
    );
  }
}

class _AtmosphericEffectsPainter extends CustomPainter {
  _AtmosphericEffectsPainter({required this.progress});

  final double progress;

  static final List<_ParticleSeed> _particles = List.generate(36, (index) {
    final rng = math.Random(index * 73 + 19);
    final isForeground = index % 3 == 0;
    return _ParticleSeed(
      baseX: rng.nextDouble(),
      baseY: rng.nextDouble(),
      radius: isForeground
          ? 1.4 + rng.nextDouble() * 1.8
          : 0.7 + rng.nextDouble() * 1.1,
      speed: isForeground
          ? 0.45 + rng.nextDouble() * 0.45
          : 0.22 + rng.nextDouble() * 0.30,
      alpha: isForeground
          ? 0.12 + rng.nextDouble() * 0.14
          : 0.05 + rng.nextDouble() * 0.08,
      driftPhase: rng.nextDouble() * math.pi * 2,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintParticles(canvas, size);
  }

  void _paintParticles(Canvas canvas, Size size) {
    final paint = Paint();

    for (final p in _particles) {
      final dy = (p.baseY - progress * p.speed) % 1.0;
      final normalizedY = dy < 0 ? dy + 1.0 : dy;
      final sway = math.sin(progress * math.pi * 2 + p.driftPhase) * 0.014;
      final normalizedX = (p.baseX + sway).clamp(0.0, 1.0);

      paint.color = AppColors.softAqua.withValues(alpha: p.alpha * 0.45);
      canvas.drawCircle(
        Offset(normalizedX * size.width, normalizedY * size.height),
        p.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AtmosphericEffectsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _ParticleSeed {
  const _ParticleSeed({
    required this.baseX,
    required this.baseY,
    required this.radius,
    required this.speed,
    required this.alpha,
    required this.driftPhase,
  });

  final double baseX;
  final double baseY;
  final double radius;
  final double speed;
  final double alpha;
  final double driftPhase;
}

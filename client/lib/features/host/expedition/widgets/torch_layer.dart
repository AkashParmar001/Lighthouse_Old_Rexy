import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/expedition_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/torch_view_data.dart';
import 'torch_light.dart';

/// Renders the dark underwater overlay and strict circular torch reveal masks
/// for up to [ExpeditionConstants.maxPlayers] (12) players.
///
/// Outside the circular torch reveal boundaries, the underlying ancient
/// underwater city remains completely hidden in deep ocean darkness.
class TorchLayer extends StatefulWidget {
  const TorchLayer({
    super.key,
    required this.torches,
    this.maxTorches = ExpeditionConstants.maxPlayers,
    this.interpolationDuration = const Duration(milliseconds: 95),
    this.darknessOpacity = 1.0,
  });

  /// Current list of player torches from the host state.
  final List<TorchViewData> torches;

  /// Upper cap on rendered torches; never exceeds
  /// [ExpeditionConstants.maxPlayers].
  final int maxTorches;

  /// Duration used to smooth movement between 15 FPS host-frame updates.
  final Duration interpolationDuration;

  /// Opacity of the unlit underwater darkness overlay (`0.0–1.0`).
  final double darknessOpacity;

  @override
  State<TorchLayer> createState() => _TorchLayerState();
}

class _TorchLayerState extends State<TorchLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curvedAnimation;

  final Map<String, _InterpolatedTorchState> _torchStates = {};

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.interpolationDuration,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _syncTorchStates(animate: false);
  }

  @override
  void didUpdateWidget(covariant TorchLayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.interpolationDuration != oldWidget.interpolationDuration) {
      _controller.duration = widget.interpolationDuration;
    }

    _syncTorchStates(animate: true);
  }

  List<TorchViewData> _filterActiveTorches() {
    final effectiveCap = widget.maxTorches.clamp(
      0,
      ExpeditionConstants.maxPlayers,
    );
    if (effectiveCap == 0 || widget.torches.isEmpty) {
      return const [];
    }

    final seenIds = <String>{};
    final visible = <TorchViewData>[];

    for (final torch in widget.torches) {
      if (torch.playerId.isEmpty || !torch.hasValidPosition) {
        continue;
      }
      if (!seenIds.add(torch.playerId)) {
        continue;
      }
      visible.add(torch);
      if (visible.length >= effectiveCap) {
        break;
      }
    }

    return visible;
  }

  void _syncTorchStates({required bool animate}) {
    final active = _filterActiveTorches();
    final activeIds = active.map((t) => t.playerId).toSet();
    final currentT = _curvedAnimation.value;

    // Remove torches that are no longer active.
    _torchStates.removeWhere((id, _) => !activeIds.contains(id));

    var positionChanged = false;

    for (final torch in active) {
      final target = torch.clampedPosition;
      final existing = _torchStates[torch.playerId];

      if (existing == null) {
        _torchStates[torch.playerId] = _InterpolatedTorchState(
          torch: torch,
          fromPosition: target,
          toPosition: target,
        );
      } else {
        final currentPos = existing.positionAt(currentT);
        if (existing.toPosition != target) {
          positionChanged = true;
        }
        existing
          ..torch = torch
          ..fromPosition = currentPos
          ..toPosition = target;
      }
    }

    if (animate && positionChanged) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _TorchRevealPainter(
            animation: _curvedAnimation,
            torchStates: _torchStates,
            darknessOpacity: widget.darknessOpacity.clamp(0.0, 1.0),
          ),
        ),
      ),
    );
  }
}

class _InterpolatedTorchState {
  _InterpolatedTorchState({
    required this.torch,
    required this.fromPosition,
    required this.toPosition,
  });

  TorchViewData torch;
  Offset fromPosition;
  Offset toPosition;

  Offset positionAt(double t) {
    return Offset(
      lerpDouble(fromPosition.dx, toPosition.dx, t) ?? toPosition.dx,
      lerpDouble(fromPosition.dy, toPosition.dy, t) ?? toPosition.dy,
    );
  }
}

class _TorchRevealPainter extends CustomPainter {
  _TorchRevealPainter({
    required this.animation,
    required this.torchStates,
    required this.darknessOpacity,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Map<String, _InterpolatedTorchState> torchStates;
  final double darknessOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    final t = animation.value;
    final rect = Offset.zero & size;

    // Layer 2 & 3: Very dark underwater overlay with dstOut circular masks.
    canvas.saveLayer(rect, Paint());

    final darknessPaint = Paint()
      ..color = AppColors.deepOcean.withValues(alpha: darknessOpacity);
    canvas.drawRect(rect, darknessPaint);

    for (final state in torchStates.values) {
      final pos = state.positionAt(t);
      TorchLight.paintRevealMask(
        canvas,
        size,
        normalizedPosition: pos,
        radiusFactor: state.torch.clampedRadiusFactor,
        intensity: state.torch.clampedIntensity,
      );
    }

    canvas.restore();

    // Optional subtle player labels below each reveal circle (no glow/spill).
    for (final state in torchStates.values) {
      final pos = state.positionAt(t);
      TorchLight.paintPlayerIdentifier(
        canvas,
        size,
        torch: state.torch,
        normalizedPosition: pos,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TorchRevealPainter oldDelegate) {
    return oldDelegate.darknessOpacity != darknessOpacity ||
        oldDelegate.animation != animation;
  }
}

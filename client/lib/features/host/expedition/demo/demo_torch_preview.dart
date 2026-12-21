import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/expedition_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/torch_view_data.dart';
import '../widgets/torch_layer.dart';
import '../widgets/underwater_scene.dart';

// DEMO ONLY — REMOVE WHEN BACKEND STREAM IS INTEGRATED.
//
// Starts with the ancient underwater city hidden in darkness for 1.2s, then
// simulates 15 FPS normalized host-frame torch updates using the central
// [ExpeditionConstants.defaultTorchRadiusFactor].

/// Temporary preview widget demonstrating strict circular torch reveals over
/// [UnderwaterScene].
class DemoTorchPreview extends StatefulWidget {
  const DemoTorchPreview({super.key, this.playerCount = 4});

  /// Number of demo players to simulate (clamped to `1..12`).
  final int playerCount;

  @override
  State<DemoTorchPreview> createState() => _DemoTorchPreviewState();
}

class _DemoTorchPreviewState extends State<DemoTorchPreview> {
  static const double _initialDarknessDelaySeconds = 1.2;

  Timer? _frameTimer;
  double _elapsedSeconds = 0.0;
  List<TorchViewData> _demoTorches = const [];

  @override
  void initState() {
    super.initState();
    _frameTimer = Timer.periodic(ExpeditionConstants.hostFrameInterval, (_) {
      if (!mounted) {
        return;
      }
      _elapsedSeconds +=
          ExpeditionConstants.hostFrameInterval.inMicroseconds / 1000000.0;

      if (_elapsedSeconds < _initialDarknessDelaySeconds) {
        return;
      }

      final activeTime = _elapsedSeconds - _initialDarknessDelaySeconds;
      setState(() {
        _demoTorches = _buildDemoTorches(activeTime);
      });
    });
  }

  List<TorchViewData> _buildDemoTorches(double t) {
    final count = widget.playerCount.clamp(1, ExpeditionConstants.maxPlayers);
    return List<TorchViewData>.generate(count, (index) {
      final phase = index * (math.pi * 2 / count);
      final speedX = 0.45 + (index % 3) * 0.15;
      final speedY = 0.50 + (index % 4) * 0.12;
      final baseX = 0.18 + (index % 4) * 0.21;
      final baseY = 0.48 + (index ~/ 4) * 0.16;

      return TorchViewData(
        playerId: 'demo-p${index + 1}',
        playerName: 'P${index + 1}',
        tintColor: index.isEven
            ? AppColors.softAqua
            : Color.lerp(AppColors.softAqua, AppColors.mutedGold, 0.35),
        normalizedPosition: Offset(
          (baseX + 0.12 * math.sin(t * speedX + phase)).clamp(0.08, 0.92),
          (baseY + 0.12 * math.cos(t * speedY + phase)).clamp(0.36, 0.88),
        ),
      );
    });
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UnderwaterScene(torchLayer: TorchLayer(torches: _demoTorches));
  }
}

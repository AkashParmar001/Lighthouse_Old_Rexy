import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/expedition_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../constants/clue_catalog.dart';
import '../models/clue_view_data.dart';
import '../models/torch_view_data.dart';
import '../widgets/clue_collection_panel.dart';
import '../widgets/clue_layer.dart';
import '../widgets/torch_layer.dart';
import '../widgets/underwater_scene.dart';

// DEMO ONLY — REMOVE WHEN BACKEND STREAM IS INTEGRATED.
//
// Demonstrates all 7 processed transparent-PNG relics from [ClueCatalog]
// inside the 16:9 underwater ancient-library scene alongside the royal
// parchment banner and moving 15 FPS torches. Discovery transitions here
// are purely time-based for UI preview; production clue discovery comes
// exclusively from Member 1's backend.

/// Temporary preview widget combining [UnderwaterScene], [ClueLayer],
/// [TorchLayer], and [ClueCollectionPanel].
class DemoCluePreview extends StatefulWidget {
  const DemoCluePreview({super.key});

  @override
  State<DemoCluePreview> createState() => _DemoCluePreviewState();
}

class _DemoCluePreviewState extends State<DemoCluePreview> {
  Timer? _frameTimer;
  double _elapsedSeconds = 0.0;
  List<TorchViewData> _demoTorches = const [];
  List<ClueViewData> _demoClues = ClueCatalog.defaultRelics;

  @override
  void initState() {
    super.initState();
    _frameTimer = Timer.periodic(ExpeditionConstants.hostFrameInterval, (_) {
      if (!mounted) {
        return;
      }
      _elapsedSeconds +=
          ExpeditionConstants.hostFrameInterval.inMicroseconds / 1000000.0;

      setState(() {
        _demoTorches = _buildDemoTorches(_elapsedSeconds);
        _demoClues = _buildDemoClues(_elapsedSeconds);
      });
    });
  }

  List<TorchViewData> _buildDemoTorches(double t) {
    if (t < 0.8) {
      return const [];
    }
    final activeTime = t - 0.8;
    return [
      TorchViewData(
        playerId: 'demo-p1',
        playerName: 'P1',
        tintColor: AppColors.softAqua,
        normalizedPosition: Offset(
          (0.36 + 0.16 * math.sin(activeTime * 0.65)).clamp(0.20, 0.94),
          (0.56 + 0.32 * math.cos(activeTime * 0.50)).clamp(0.18, 0.94),
        ),
      ),
      TorchViewData(
        playerId: 'demo-p2',
        playerName: 'P2',
        tintColor: Color.lerp(AppColors.softAqua, AppColors.mutedGold, 0.35),
        normalizedPosition: Offset(
          (0.68 + 0.24 * math.cos(activeTime * 0.55)).clamp(0.20, 0.94),
          (0.62 + 0.30 * math.sin(activeTime * 0.68)).clamp(0.18, 0.94),
        ),
      ),
    ];
  }

  List<ClueViewData> _buildDemoClues(double t) {
    // Purely time-based demo loop (14s):
    // 0-5s: all 7 relics undiscovered
    // 5-9s: Ancient Statue discovered
    // 9-14s: Ancient Statue & Treasure Chest discovered
    final cycle = t % 14.0;

    return ClueCatalog.defaultRelics
        .map((clue) {
          if (clue.id == 'ancient_statue' && cycle >= 5.0) {
            return clue.copyWith(state: CluePresentationState.discovered);
          }
          if (clue.id == 'treasure_chest' && cycle >= 9.0) {
            return clue.copyWith(state: CluePresentationState.discovered);
          }
          return clue;
        })
        .toList(growable: false);
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UnderwaterScene(
      clueLayer: ClueLayer(clues: _demoClues),
      torchLayer: TorchLayer(torches: _demoTorches),
      hudLayer: ClueCollectionPanel(clues: _demoClues),
    );
  }
}

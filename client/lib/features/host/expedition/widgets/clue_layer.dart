import 'package:material_ui/material_ui.dart';

import '../../../../core/utilities/coordinate_mapper.dart';
import '../models/clue_view_data.dart';
import 'clue_visual.dart';

/// Renders externally supplied in-world clue objects inside [UnderwaterScene],
/// positioned independently of the background artwork and underneath
/// [TorchLayer] so player torch masks reveal them naturally.
class ClueLayer extends StatelessWidget {
  const ClueLayer({super.key, required this.clues});

  /// Authoritative clue list from the host/game state.
  final List<ClueViewData> clues;

  @override
  Widget build(BuildContext context) {
    final activeClues = clues
        .where((c) => !c.isHidden && c.hasValidPosition && c.id.isNotEmpty)
        .toList(growable: false);

    if (activeClues.isEmpty) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sceneSize = constraints.biggest;
          if (sceneSize.isEmpty) {
            return const SizedBox.shrink();
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              for (final clue in activeClues)
                _buildPositionedClue(clue, sceneSize),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPositionedClue(ClueViewData clue, Size sceneSize) {
    final center = CoordinateMapper.toSceneOffset(
      clue.clampedPosition,
      sceneSize,
    );
    final sizePx = (sceneSize.width * clue.clampedSizeFactor).clamp(24.0, 80.0);

    return Positioned(
      key: ValueKey<String>(clue.id),
      left: center.dx - sizePx / 2,
      top: center.dy - sizePx / 2,
      width: sizePx,
      height: sizePx,
      child: ClueVisual(clue: clue, sizePx: sizePx),
    );
  }
}

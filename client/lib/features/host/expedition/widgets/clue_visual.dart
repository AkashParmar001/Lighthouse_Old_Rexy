import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../models/clue_view_data.dart';

/// Renders a single processed transparent-PNG underwater relic inside
/// [ClueLayer].
///
/// Sits underneath [TorchLayer] so undiscovered relics are naturally revealed
/// only when a player's circular torch mask passes over them. When
/// [CluePresentationState.discovered] arrives, the relic smoothly fades and
/// scales out without disturbing the underlying background artwork.
class ClueVisual extends StatefulWidget {
  const ClueVisual({super.key, required this.clue, required this.sizePx});

  final ClueViewData clue;
  final double sizePx;

  @override
  State<ClueVisual> createState() => _ClueVisualState();
}

class _ClueVisualState extends State<ClueVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _disappearController;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  bool _removed = false;

  @override
  void initState() {
    super.initState();
    _disappearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _disappearController, curve: Curves.easeOutCubic),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.72).animate(
      CurvedAnimation(parent: _disappearController, curve: Curves.easeInCubic),
    );

    _disappearController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _removed = true;
        });
      }
    });

    if (widget.clue.isDiscovered) {
      _removed = true;
      _disappearController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ClueVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clue.state != widget.clue.state) {
      if (widget.clue.isDiscovered) {
        if (!_removed && !_disappearController.isAnimating) {
          _disappearController.forward(from: 0.0);
        }
      } else if (widget.clue.isUndiscovered) {
        _removed = false;
        _disappearController.value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _disappearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clue.isHidden || _removed) {
      return const SizedBox.shrink();
    }

    final assetPath = widget.clue.imageAssetPath;
    if (assetPath == null || assetPath.isEmpty) {
      return const SizedBox.shrink();
    }

    // Subtle underwater teal integration so relics blend naturally with the
    // submerged ruins while preserving their original colors and details.
    final relicWidget = SizedBox(
      width: widget.sizePx,
      height: widget.sizePx,
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(
          AppColors.seaGreen.withValues(alpha: 0.14),
          BlendMode.srcATop,
        ),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );

    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(scale: _scale, child: relicWidget),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Approved colour palette for Torch Together.
///
/// Sourced directly from `Torch_Together_UI_UX_Design.md` (Section 9.2).
abstract final class AppColors {
  /// Main background (`#07191D`).
  static const Color deepOcean = Color(0xFF07191D);

  /// Panels and underwater environment (`#102F32`).
  static const Color darkTeal = Color(0xFF102F32);

  /// Secondary surfaces (`#315B58`).
  static const Color seaGreen = Color(0xFF315B58);

  /// Highlights and primary actions (`#B7A77D`).
  static const Color mutedGold = Color(0xFFB7A77D);

  /// Main readable text (`#F1E9D8`).
  static const Color warmIvory = Color(0xFFF1E9D8);

  /// Supporting text (`#B5C8C2`).
  static const Color softAqua = Color(0xFFB5C8C2);

  /// Secondary details and muted labels (`#78948D`).
  static const Color mutedStone = Color(0xFF78948D);

  /// Translucent glass panel fill derived from [darkTeal].
  static final Color glassSurface = darkTeal.withValues(alpha: 0.72);

  /// Subtle glass panel border derived from [mutedGold].
  static final Color glassBorder = mutedGold.withValues(alpha: 0.35);

  /// Subtle divider derived from [mutedStone].
  static final Color subtleDivider = mutedStone.withValues(alpha: 0.25);
}

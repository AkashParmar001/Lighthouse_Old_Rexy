import 'package:material_ui/material_ui.dart';

/// 8-point spacing system, corner radii, and border widths for Torch Together.
///
/// Sourced from `Torch_Together_UI_UX_Design.md` (Sections 9.4 & 9.5).
abstract final class AppSpacing {
  /// Small gaps (8 px).
  static const double xs = 8.0;

  /// Standard spacing (16 px).
  static const double sm = 16.0;

  /// Component spacing (24 px).
  static const double md = 24.0;

  /// Section spacing (32 px).
  static const double lg = 32.0;

  /// Major layout spacing (48 px).
  static const double xl = 48.0;

  /// Restrained corner radius for small badges and inputs.
  static const double radiusSm = 8.0;

  /// Restrained corner radius for standard glass panels and buttons.
  static const double radiusMd = 12.0;

  /// Restrained corner radius for larger overlays.
  static const double radiusLg = 16.0;

  /// Thin border width for glass surfaces.
  static const double borderThin = 1.0;

  /// Emphasized border width for focused inputs or active highlights.
  static const double borderMedium = 1.5;

  /// Standard internal panel padding (16 px).
  static const EdgeInsets panelPaddingSm = EdgeInsets.all(sm);

  /// Component internal panel padding (24 px).
  static const EdgeInsets panelPaddingMd = EdgeInsets.all(md);

  /// Section-level padding (32 px).
  static const EdgeInsets panelPaddingLg = EdgeInsets.all(lg);
}

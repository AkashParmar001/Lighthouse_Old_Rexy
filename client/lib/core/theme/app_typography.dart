import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography hierarchy for Torch Together.
///
/// Preferred fonts are `Inter` and `Manrope` per `Torch_Together_UI_UX_Design.md`
/// (Section 9.3). Until font assets are bundled in `pubspec.yaml`, Flutter
/// resolves against system/platform fallbacks cleanly.
abstract final class AppTypography {
  /// Preferred font family fallback order.
  static const List<String> fontFamilyFallback = ['Inter', 'Manrope'];

  static TextStyle _baseStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFamilyFallback: fontFamilyFallback,
    );
  }

  /// Main heading: 36–44 px (40 px).
  static final TextStyle mainHeading = _baseStyle(
    fontSize: 40.0,
    fontWeight: FontWeight.w600,
    color: AppColors.warmIvory,
    height: 1.15,
    letterSpacing: -0.5,
  );

  /// Screen heading: 26–32 px (28 px).
  static final TextStyle screenHeading = _baseStyle(
    fontSize: 28.0,
    fontWeight: FontWeight.w600,
    color: AppColors.warmIvory,
    height: 1.2,
    letterSpacing: -0.25,
  );

  /// Section heading: 18–22 px (20 px).
  static final TextStyle sectionHeading = _baseStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w500,
    color: AppColors.warmIvory,
    height: 1.3,
  );

  /// Body text: 14–16 px (15 px).
  static final TextStyle body = _baseStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    color: AppColors.warmIvory,
    height: 1.5,
  );

  /// Supporting text: 12–14 px (13 px).
  static final TextStyle supporting = _baseStyle(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
    color: AppColors.softAqua,
    height: 1.45,
  );

  /// Small labels: 10–12 px (11 px).
  static final TextStyle smallLabel = _baseStyle(
    fontSize: 11.0,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedStone,
    height: 1.3,
    letterSpacing: 0.4,
  );

  /// Material [TextTheme] mapped to the Torch Together hierarchy.
  static final TextTheme textTheme = TextTheme(
    displaySmall: mainHeading,
    headlineMedium: screenHeading,
    titleLarge: sectionHeading,
    bodyLarge: body,
    bodyMedium: supporting,
    labelSmall: smallLabel,
  );
}

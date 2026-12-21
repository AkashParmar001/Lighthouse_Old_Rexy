import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Application theme configuration for Torch Together.
///
/// Combines the deep underwater palette, refined typography, and restrained
/// glass-inspired surface styling.
abstract final class AppTheme {
  /// Primary dark underwater theme shared across Host and Player views.
  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.mutedGold,
      onPrimary: AppColors.deepOcean,
      secondary: AppColors.seaGreen,
      onSecondary: AppColors.warmIvory,
      surface: AppColors.darkTeal,
      onSurface: AppColors.warmIvory,
      onSurfaceVariant: AppColors.softAqua,
      outline: AppColors.mutedStone,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.deepOcean,
      textTheme: AppTypography.textTheme,
      dividerTheme: DividerThemeData(
        color: AppColors.subtleDivider,
        thickness: AppSpacing.borderThin,
        space: AppSpacing.sm,
      ),
      cardTheme: CardThemeData(
        color: AppColors.glassSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(
            color: AppColors.glassBorder,
            width: AppSpacing.borderThin,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mutedGold,
          foregroundColor: AppColors.deepOcean,
          disabledBackgroundColor: AppColors.seaGreen.withValues(alpha: 0.45),
          disabledForegroundColor: AppColors.mutedStone,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: AppTypography.body.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.deepOcean,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkTeal.withValues(alpha: 0.8),
        hintStyle: AppTypography.supporting.copyWith(
          color: AppColors.mutedStone,
        ),
        labelStyle: AppTypography.supporting,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(
            color: AppColors.glassBorder,
            width: AppSpacing.borderThin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: const BorderSide(
            color: AppColors.mutedGold,
            width: AppSpacing.borderMedium,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'earythm_colors.dart';
import 'earythm_spacing.dart';
import 'earythm_typography.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: EarythmColors.accentPurple,
      onPrimary: Colors.white,
      secondary: EarythmColors.accentCyan,
      onSecondary: EarythmColors.bgBase,
      surface: EarythmColors.bgSurface,
      onSurface: EarythmColors.textPrimary,
      surfaceContainerHighest: EarythmColors.bgElevated,
      onSurfaceVariant: EarythmColors.textSecondary,
      outline: EarythmColors.borderStrong,
      outlineVariant: EarythmColors.border,
      error: EarythmColors.danger,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: EarythmColors.bgBase,
      canvasColor: EarythmColors.bgBase,
      splashFactory: InkSparkle.splashFactory,
      textTheme: EarythmTypography.toTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: EarythmTypography.title,
        iconTheme: IconThemeData(color: EarythmColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: EarythmColors.bgSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EarythmRadius.card),
          side: const BorderSide(color: EarythmColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: EarythmColors.border,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: EarythmColors.bgElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(EarythmRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EarythmColors.bgElevated,
        contentTextStyle: EarythmTypography.bodySmall,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EarythmRadius.control),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: EarythmColors.accentPurple,
        inactiveTrackColor: EarythmColors.bgElevated,
        thumbColor: EarythmColors.textPrimary,
        overlayColor: EarythmColors.accentPurple.withValues(alpha: 0.15),
        trackHeight: 3,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : EarythmColors.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? EarythmColors.accentPurple
              : EarythmColors.bgElevated,
        ),
        trackOutlineColor: WidgetStateProperty.all(EarythmColors.borderStrong),
      ),
    );
  }
}

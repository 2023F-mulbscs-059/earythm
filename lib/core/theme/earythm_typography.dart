import 'package:flutter/material.dart';

import 'earythm_colors.dart';

/// EARYTHM type scale.
///
/// Fonts are declared by family name; add the Sora / Inter / JetBrains Mono
/// font files under assets/fonts and register them in pubspec.yaml to get
/// the exact design. Until then the platform default family is used.
abstract final class EarythmTypography {
  static const displayL = TextStyle(
    fontFamily: 'Sora',
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w600,
    color: EarythmColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const headline = TextStyle(
    fontFamily: 'Sora',
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    color: EarythmColors.textPrimary,
    letterSpacing: -0.3,
  );

  static const title = TextStyle(
    fontFamily: 'Sora',
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w500,
    color: EarythmColors.textPrimary,
  );

  static const body = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    color: EarythmColors.textPrimary,
  );

  static const bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: EarythmColors.textSecondary,
  );

  static const label = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: EarythmColors.textSecondary,
    letterSpacing: 0.2,
  );

  static const mono = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: EarythmColors.textSecondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static TextTheme toTextTheme() => const TextTheme(
        displayLarge: displayL,
        displayMedium: displayL,
        headlineLarge: headline,
        headlineMedium: headline,
        titleLarge: title,
        titleMedium: title,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: bodySmall,
        labelLarge: label,
        labelMedium: label,
        labelSmall: label,
      );
}

import 'package:flutter/material.dart';

/// EARYTHM color tokens. Dark-only in v1.
abstract final class EarythmColors {
  // Surfaces
  static const bgBase = Color(0xFF05060F);
  static const bgSurface = Color(0xFF0B0D1C);
  static const bgElevated = Color(0xFF121530);
  static const bgOverlay = Color(0xCC05060F);

  // Borders
  static const border = Color(0x14FFFFFF);
  static const borderStrong = Color(0x29FFFFFF);

  // Text
  static const textPrimary = Color(0xFFF4F5FF);
  static const textSecondary = Color(0xFFA3A8C3);
  static const textMuted = Color(0xFF5C6180);

  // Accents
  static const accentPurple = Color(0xFF8B5CF6);
  static const accentPurpleBright = Color(0xFFA78BFA);
  static const accentCyan = Color(0xFF22D3EE);

  // Semantic
  static const success = Color(0xFF34D399);
  static const warning = Color(0xFFFBBF24);
  static const danger = Color(0xFFF87171);

  /// The one signature gradient: EQ curve, progress. Never backgrounds.
  static const eqGradient = LinearGradient(
    colors: [accentPurple, accentCyan],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

import 'dart:math' as math;

import 'sound_band.dart';

/// One calibration decision: the user preferred variant A or B.
class CalibrationRound {
  const CalibrationRound({
    required this.focusBands,
    required this.variantA,
    required this.variantB,
    required this.preferredB,
  });

  /// Indices into [SoundBand.bands] this round probed.
  final List<int> focusBands;
  final List<double> variantA;
  final List<double> variantB;
  final bool preferredB;
}

/// The derived result of a calibration session.
class SoundIdResult {
  const SoundIdResult({
    required this.gains,
    required this.personality,
    required this.dimensions,
  });

  /// 10 band gains in dB, clamped to +-6.
  final List<double> gains;
  final String personality;

  /// bass, vocal, warmth, treble, detail, spaciousness in 0..1.
  final Map<String, double> dimensions;

  Map<String, dynamic> toJson() => {
        'gains': gains,
        'personality': personality,
        'dimensions': dimensions,
      };

  static SoundIdResult fromJson(Map<String, dynamic> json) => SoundIdResult(
        gains: [for (final g in json['gains'] as List) (g as num).toDouble()],
        personality: json['personality'] as String,
        dimensions: {
          for (final e in (json['dimensions'] as Map).entries)
            e.key.toString(): (e.value as num).toDouble(),
        },
      );
}

/// Preference scoring for EARYTHM's Sound ID.
///
/// Not a hearing test: each round compares two EQ variants of the same
/// sample and records which one the listener preferred. Preferences are
/// tallied per band group and mapped onto a curve.
abstract final class SoundIdEngine {
  /// The variant pair for round [round] (0-based), over the low/mid/high
  /// groups. Variants differ by +-[delta] dB on the focus bands.
  static (List<double>, List<double>, List<int>) variantsFor(int round) {
    final delta = 4.0;
    final focus = switch (round % 3) {
      0 => [0, 1, 2], // bass
      1 => [4, 5, 6], // mid / vocal
      _ => [7, 8, 9], // treble
    };
    final a = List<double>.filled(10, 0);
    final b = List<double>.filled(10, 0);
    for (final i in focus) {
      a[i] = -delta;
      b[i] = delta;
    }
    return (a, b, focus);
  }

  static const roundCount = 6;

  static SoundIdResult compute(List<CalibrationRound> rounds) {
    final scores = List<double>.filled(10, 0);
    var bassWins = 0;
    var trebleWins = 0;
    var vocalWins = 0;

    for (final r in rounds) {
      final sign = r.preferredB ? 1.0 : -1.0;
      for (final i in r.focusBands) {
        scores[i] += sign;
      }
      final group = SoundBand.bands[r.focusBands.first].group;
      if (sign > 0) {
        switch (group) {
          case 'bass':
            bassWins++;
          case 'treble':
            trebleWins++;
          default:
            vocalWins++;
        }
      }
    }

    final maxScore = rounds.isEmpty ? 1 : math.max(1, rounds.length ~/ 2);
    final gains = [
      for (final s in scores) (s / maxScore * 5).clamp(-6.0, 6.0),
    ];

    final bass = _norm(gains.sublist(0, 3));
    final vocal = _norm(gains.sublist(4, 7));
    final treble = _norm(gains.sublist(7, 10));
    final warmth = _norm([-gains[8], -gains[9], gains[1]]);
    final detail = _norm(gains.sublist(6, 10));
    final space = _norm([-gains[5], gains[7]]);

    final dimensions = {
      'Bass': bass,
      'Vocal': vocal,
      'Warmth': warmth,
      'Treble': treble,
      'Detail': detail,
      'Space': space,
    };

    return SoundIdResult(
      gains: gains,
      personality: _personality(gains, bassWins, trebleWins, vocalWins),
      dimensions: dimensions,
    );
  }

  static double _norm(List<double> values) {
    final avg = values.reduce((a, b) => a + b) / values.length;
    // Map -6..+6 dB to 0..1, biased above neutral.
    return ((avg + 6) / 12 * 0.6 + 0.35).clamp(0.05, 1.0);
  }

  static String _personality(
    List<double> gains,
    int bassWins,
    int trebleWins,
    int vocalWins,
  ) {
    final bass = gains.sublist(0, 3).reduce((a, b) => a + b) / 3;
    final treble = gains.sublist(7, 10).reduce((a, b) => a + b) / 3;
    final vocal = gains.sublist(4, 7).reduce((a, b) => a + b) / 3;
    if (bass > 1.5 && treble < -1) return 'Deep & Warm';
    if (bass > 1.5) return 'Bass Explorer';
    if (vocal > 1.5 || vocalWins > bassWins) return 'Vocal Enthusiast';
    if (treble > 1.5) return 'Bright & Detailed';
    if (treble < -1.5) return 'Soft & Relaxed';
    return 'Balanced Listener';
  }
}

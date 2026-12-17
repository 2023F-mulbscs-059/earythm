import 'dart:math' as math;

/// One "can you hear it?" response in the multi-frequency test.
class HearingResponse {
  const HearingResponse({
    required this.frequencyHz,
    required this.heard,
    required this.levelDb,
  });

  final double frequencyHz;
  final bool heard;

  /// Presentation level relative to full scale (dBFS), e.g. -40.
  final double levelDb;
}

/// Age bracket with a built-in high-frequency sensitivity baseline.
///
/// These are broad population averages used only to pick a starting test
/// level. They are not a diagnosis and never label anyone "impaired".
enum AgeBracket {
  teens('13-19', 0),
  twenties('20-29', 2),
  thirties('30-39', 4),
  forties('40-49', 7),
  fifties('50-59', 10),
  sixties('60-69', 14),
  seventies('70+', 18);

  const AgeBracket(this.label, this.highFrequencyAdjustDb);

  final String label;

  /// Extra dB used to start high-frequency tones louder for older listeners,
  /// so the test stays short without assuming any outcome.
  final double highFrequencyAdjustDb;
}

/// Average human hearing is most sensitive around 2-5 kHz, so test tones are
/// level-compensated to feel equally loud across the spectrum.
abstract final class HearingTestEngine {
  static const testFrequencies = <double>[
    125,
    250,
    500,
    1000,
    2000,
    4000,
    8000,
  ];

  /// Equal-loudness-ish offset per frequency (dB), from the inverse of
  /// standard equal-loudness contours. Positive = needs more level.
  static double compensationFor(double frequencyHz) {
    final f = frequencyHz.clamp(20.0, 20000.0);
    if (f < 1000) return 6 * (math.log(1000 / f) / math.ln2).clamp(0, 6);
    if (f <= 4000) return 0;
    return 3 * (math.log(f / 4000) / math.ln2).clamp(0, 2.5);
  }

  /// Level (dBFS) for a tone at [frequencyHz] for this listener.
  static double levelFor(double frequencyHz, AgeBracket age) {
    final base = -42.0;
    final highFreq = frequencyHz >= 4000 ? age.highFrequencyAdjustDb : 0.0;
    return base + compensationFor(frequencyHz) + highFreq;
  }

  /// Smooth response curve (10 bands) that gently lifts frequencies the
  /// listener could not hear. Never more than +4 dB per band: EQ cannot
  /// restore hearing, it can only balance what is audible.
  static List<double> optimizedCurve(List<HearingResponse> responses) {
    final gains = List<double>.filled(10, 0);
    if (responses.isEmpty) return gains;
    for (final r in responses) {
      if (r.heard) continue;
      for (var i = 0; i < 10; i++) {
        final bandFreq = _bandFreqs[i];
        final octaves = (math.log(bandFreq / r.frequencyHz) / math.ln2).abs();
        if (octaves > 2) continue;
        // Gaussian falloff: full lift at the missed tone, fading per octave.
        final lift = 4.0 * math.exp(-(octaves * octaves) / 1.2);
        gains[i] = math.max(gains[i], lift);
      }
    }
    // Smooth neighbors so the curve is musical, not spiky.
    final smooth = List<double>.of(gains);
    for (var i = 1; i < 9; i++) {
      smooth[i] = (gains[i - 1] + 2 * gains[i] + gains[i + 1]) / 4;
    }
    return [for (final g in smooth) g.clamp(0.0, 4.0)];
  }

  /// Blends the hearing curve with the preference test curve (each 0..6 dB).
  static List<double> blend(List<double> hearing, List<double> preference) => [
        for (var i = 0; i < hearing.length; i++)
          (hearing[i] + preference[i]).clamp(-6.0, 6.0),
      ];

  static const _bandFreqs = <double>[
    31,
    62,
    125,
    250,
    500,
    1000,
    2000,
    4000,
    8000,
    16000,
  ];
}

/// Maps a live microphone dB reading onto the 0..1 meter and a verdict.
class NoiseMeter {
  const NoiseMeter(this.db);

  final double db;

  static const quietThreshold = 40.0;

  double get fraction => (db / 60).clamp(0.0, 1.0);
  bool get tooLoud => db > 45;
  bool get borderline => db > quietThreshold && db <= 45;

  String get verdict => tooLoud
      ? 'Too loud here. Move somewhere quieter.'
      : borderline
          ? 'A bit noisy. Results may be less precise.'
          : 'Quiet enough to start.';
}

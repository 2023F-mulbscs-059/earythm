import 'dart:math' as math;

import 'biquad.dart';
import 'wav_codec.dart';

/// Offline reference sample + EQ rendering.
///
/// This is real DSP done in Dart: the sample is filtered through a cascade of
/// peaking biquads, so the A/B variants genuinely differ in frequency
/// content and can be played back with any WAV-capable player.
abstract final class EqRenderer {
  static const sampleRate = WavCodec.sampleRate;

  /// A 3-second reference mix that has energy in every EQ band.
  static List<double> referenceSample({int rate = sampleRate}) {
    const durationSec = 3.0;
    const freqs = <double>[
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
    final count = (durationSec * rate).round();
    final out = List<double>.filled(count, 0);

    for (var i = 0; i < count; i++) {
      final t = i / rate;
      // Envelope: 0.3 s fade in/out.
      final fadeIn = (t / 0.3).clamp(0.0, 1.0);
      final fadeOut = ((durationSec - t) / 0.3).clamp(0.0, 1.0);
      final env = fadeIn * fadeOut;

      var s = 0.0;
      for (var b = 0; b < freqs.length; b++) {
        // Slow per-band tremolo keeps the mix musical, not a static test tone.
        final tremolo =
            0.85 + 0.15 * math.sin(2 * math.pi * (0.5 + b * 0.1) * t);
        s += 0.10 * tremolo * math.sin(2 * math.pi * freqs[b] * t);
      }
      // A vibrato "voice" around 1 kHz for the vocal dimension.
      final vibrato = 1 + 0.004 * math.sin(2 * math.pi * 5 * t);
      s += 0.14 * math.sin(2 * math.pi * 1000 * vibrato * t);

      out[i] = s * env;
    }
    return _normalize(out, 0.8);
  }

  /// Applies a cascade of peaking filters (one per band with non-zero gain).
  static List<double> applyEq(
    List<double> input,
    List<double> frequencies,
    List<double> gains, {
    double q = 1.0,
    int rate = sampleRate,
  }) {
    var current = input;
    for (var b = 0; b < frequencies.length; b++) {
      if (gains[b].abs() < 0.01) continue;
      final filter = Biquad.peaking(
        frequency: frequencies[b],
        gainDb: gains[b],
        q: q,
        sampleRate: rate.toDouble(),
      );
      final next = List<double>.filled(current.length, 0);
      for (var i = 0; i < current.length; i++) {
        next[i] = filter.process(current[i]);
      }
      current = next;
    }
    // Loudness match across variants: normalize by RMS (closer to perceived
    // loudness than peak), then clamp so the result never clips.
    return _matchLoudness(current, targetRms: 0.15);
  }

  /// Scales samples to [targetRms] (perceived-loudness proxy) and limits the
  /// peak to 0.9 so an A/B switch compares tone, not volume, without clipping.
  static List<double> _matchLoudness(
    List<double> samples, {
    required double targetRms,
  }) {
    if (samples.isEmpty) return samples;
    var sumSq = 0.0;
    for (final s in samples) {
      sumSq += s * s;
    }
    final rms = math.sqrt(sumSq / samples.length);
    if (rms == 0) return samples;
    var scale = targetRms / rms;
    var peak = 0.0;
    for (final s in samples) {
      final a = s.abs() * scale;
      if (a > peak) peak = a;
    }
    if (peak > 0.9) scale *= 0.9 / peak;
    return [for (final s in samples) s * scale];
  }

  static List<double> _normalize(List<double> samples, double target) {
    var peak = 0.0;
    for (final s in samples) {
      final a = s.abs();
      if (a > peak) peak = a;
    }
    if (peak == 0) return samples;
    final scale = target / peak;
    return [for (final s in samples) s * scale];
  }
}

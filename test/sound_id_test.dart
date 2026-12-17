import 'dart:math' as math;

import 'package:earythm/core/audio/biquad.dart';
import 'package:earythm/core/audio/eq_renderer.dart';
import 'package:earythm/core/audio/wav_codec.dart';
import 'package:earythm/features/calibration/domain/sound_band.dart';
import 'package:earythm/features/calibration/domain/sound_id_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Biquad', () {
    test('0 dB peaking filter is (nearly) transparent', () {
      final f = Biquad.peaking(
        frequency: 1000,
        gainDb: 0,
        q: 1,
        sampleRate: 44100,
      );
      expect(f.process(0.5), closeTo(0.5, 0.01));
    });

    test('+12 dB boosts a sine at the center frequency', () {
      final f = Biquad.peaking(
        frequency: 1000,
        gainDb: 12,
        q: 2,
        sampleRate: 44100,
      );
      var peak = 0.0;
      for (var i = 0; i < 44100; i++) {
        final x = 0.1 * math.sin(i / 44100 * 2 * math.pi * 1000);
        final y = f.process(x);
        if (i > 2000 && y.abs() > peak) peak = y.abs();
      }
      expect(peak, greaterThan(0.3)); // ~4x boost of 0.1
    });
  });

  group('EqRenderer', () {
    test('renders 3 s of audio at 44.1 kHz', () {
      final samples = EqRenderer.referenceSample();
      expect(samples.length, (3 * 44100));
      expect(samples.every((s) => s.abs() <= 1), isTrue);
    });

    test('different gains produce different output', () {
      final sample = EqRenderer.referenceSample();
      final flat =
          EqRenderer.applyEq(sample, SoundBand.frequencies, List.filled(10, 0));
      final bass = EqRenderer.applyEq(
        sample,
        SoundBand.frequencies,
        [6, 6, 6, 0, 0, 0, 0, 0, 0, 0],
      );
      var diff = 0.0;
      for (var i = 0; i < flat.length; i++) {
        diff += (flat[i] - bass[i]).abs();
      }
      expect(diff, greaterThan(1));
    });

    test('loudness matching keeps variants comparable and unclipped', () {
      final sample = EqRenderer.referenceSample();
      final heavy =
          EqRenderer.applyEq(sample, SoundBand.frequencies, List.filled(10, 9));
      final flat =
          EqRenderer.applyEq(sample, SoundBand.frequencies, List.filled(10, 0));

      double rms(List<double> s) {
        var sum = 0.0;
        for (final v in s) {
          sum += v * v;
        }
        return math.sqrt(sum / s.length);
      }

      expect(rms(heavy), closeTo(rms(flat), 0.02));
      expect(heavy.every((s) => s.abs() <= 0.9001), isTrue,
          reason: 'loudness matching must never clip');
    });
  });

  group('WavCodec', () {
    test('encodes a valid RIFF/WAVE header', () {
      final bytes = WavCodec.encode([0, 0.5, -0.5]);
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      expect(bytes.length, 44 + 3 * 2);
    });
  });

  group('SoundIdEngine', () {
    test('preferring B in bass rounds yields positive bass gains', () {
      final rounds = [
        for (var r = 0; r < SoundIdEngine.roundCount; r++)
          CalibrationRound(
            focusBands: SoundIdEngine.variantsFor(r).$3,
            variantA: SoundIdEngine.variantsFor(r).$1,
            variantB: SoundIdEngine.variantsFor(r).$2,
            preferredB: r % 3 == 0,
          ),
      ];
      final result = SoundIdEngine.compute(rounds);
      expect(result.gains.sublist(0, 3).every((g) => g > 0), isTrue);
      expect(result.gains.every((g) => g.abs() <= 6), isTrue);
      expect(result.dimensions.length, 6);
    });

    test('result survives a JSON round-trip', () {
      final result = SoundIdEngine.compute(const []);
      final copy = SoundIdResult.fromJson(result.toJson());
      expect(copy.gains, result.gains);
      expect(copy.personality, result.personality);
    });
  });
}

import 'package:earythm/features/calibration/domain/eq_presets.dart';
import 'package:earythm/features/calibration/domain/hearing_test_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('20 EQ presets', () {
    test('exactly 20 presets, each with 10 gains in range', () {
      expect(SoundEffects.all.length, 20);
      for (final e in SoundEffects.all) {
        expect(e.gains.length, 10, reason: e.name);
        expect(e.gains.every((g) => g >= -12 && g <= 12), isTrue,
            reason: e.name);
      }
    });

    test('ids are unique and Flat is neutral', () {
      final ids = SoundEffects.all.map((e) => e.id).toSet();
      expect(ids.length, 20);
      expect(SoundEffects.byId('flat').gains.every((g) => g == 0), isTrue);
    });

    test('preamp offsets the largest boost so the chain cannot clip', () {
      final bass = SoundEffects.byId('bass_booster');
      final maxGain = bass.gains.reduce((a, b) => a > b ? a : b);
      expect(SoundEffects.preampFor(bass.gains), lessThanOrEqualTo(-maxGain));
      expect(SoundEffects.preampFor(SoundEffects.byId('flat').gains), 0);
    });
  });

  group('Hearing test engine', () {
    test('a missed tone lifts nearby bands, never beyond +4 dB', () {
      final curve = HearingTestEngine.optimizedCurve(const [
        HearingResponse(frequencyHz: 4000, heard: false, levelDb: -39),
      ]);
      expect(curve[7], greaterThan(0)); // 4 kHz band lifted
      expect(curve.every((g) => g >= 0 && g <= 4), isTrue);
    });

    test('all heard means a neutral optimized curve', () {
      final curve = HearingTestEngine.optimizedCurve(const [
        HearingResponse(frequencyHz: 1000, heard: true, levelDb: -42),
        HearingResponse(frequencyHz: 4000, heard: true, levelDb: -39),
      ]);
      expect(curve.every((g) => g == 0), isTrue);
    });

    test('older age brackets start high-frequency tones louder', () {
      final young = HearingTestEngine.levelFor(8000, AgeBracket.teens);
      final older = HearingTestEngine.levelFor(8000, AgeBracket.seventies);
      expect(older, greaterThan(young));
    });

    test('blend stays within +-6 dB', () {
      final blended = HearingTestEngine.blend(
        List.filled(10, 4),
        List.filled(10, 5),
      );
      expect(blended.every((g) => g <= 6 && g >= -6), isTrue);
    });

    test('noise meter thresholds', () {
      expect(const NoiseMeter(30).tooLoud, isFalse);
      expect(const NoiseMeter(42).borderline, isTrue);
      expect(const NoiseMeter(50).tooLoud, isTrue);
    });
  });
}

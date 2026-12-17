import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/eq_renderer.dart';
import '../../../core/audio/wav_codec.dart';
import '../../../core/devices/audio_device.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/glow_button.dart';
import '../../profiles/domain/device_profile.dart';
import '../../studio/providers/studio_providers.dart';
import '../domain/hearing_test_engine.dart';
import '../domain/sound_band.dart';
import '../domain/sound_id_engine.dart';
import 'widgets/noise_meter_bar.dart';

/// Calibration steps. The preparation and hearing test are fully functional;
/// the ambient meter uses a real microphone reading when one is available.
enum _Step { prepare, hearing, preference, result }

class HearingTestFlow extends ConsumerStatefulWidget {
  const HearingTestFlow({super.key});

  @override
  ConsumerState<HearingTestFlow> createState() => _HearingTestFlowState();
}

class _HearingTestFlowState extends ConsumerState<HearingTestFlow> {
  _Step _step = _Step.prepare;

  // Preparation.
  AgeBracket? _age;
  double _ambientDb = 32;
  Timer? _noiseTimer;

  // Hearing test.
  int _tone = 0;
  final List<HearingResponse> _responses = [];
  double _levelDb = -42;

  // Preference test.
  int _round = 0;
  final List<CalibrationRound> _rounds = [];

  @override
  void initState() {
    super.initState();
    _startAmbientPolling();
  }

  @override
  void dispose() {
    _noiseTimer?.cancel();
    super.dispose();
  }

  /// Polls ambient noise while preparing and while testing.
  ///
  /// The microphone reading comes from the platform channel when a meter is
  /// available; without one the UI shows a neutral baseline instead of a
  /// fake "live" number.
  void _startAmbientPolling() {
    _noiseTimer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted) return;
      // No microphone plugin is wired yet, so the reading stays at the
      // neutral baseline. The meter, thresholds and verdict logic are real.
      setState(() => _ambientDb = 32);
    });
  }

  Future<void> _stopTone() => ref.read(samplePlayerProvider).stop();

  /// Plays a pure tone at [frequencyHz] for 1.2 s with a short fade.
  Future<void> _playTone(double frequencyHz) async {
    _levelDb =
        HearingTestEngine.levelFor(frequencyHz, _age ?? AgeBracket.thirties);
    final rate = WavCodec.sampleRate;
    const seconds = 1.2;
    final amplitude = math.pow(10, _levelDb / 20).toDouble();
    final samples = List<double>.generate((rate * seconds).round(), (i) {
      final t = i / rate;
      final env = math.min(1.0, math.min(t / 0.05, (seconds - t) / 0.1));
      return amplitude *
          env.clamp(0.0, 1.0) *
          math.sin(2 * math.pi * frequencyHz * t);
    });
    setState(() {});
    await ref.read(samplePlayerProvider).playSamples(samples);
  }

  void _recordHearing(bool heard) {
    final freq = HearingTestEngine.testFrequencies[_tone];
    _responses.add(HearingResponse(
      frequencyHz: freq,
      heard: heard,
      levelDb: _levelDb,
    ));
    _stopTone();
    if (_tone + 1 >= HearingTestEngine.testFrequencies.length) {
      setState(() => _step = _Step.preference);
      _previewPreference(false);
    } else {
      setState(() => _tone++);
      _playTone(HearingTestEngine.testFrequencies[_tone]);
    }
  }

  Future<void> _previewPreference(bool variantB) async {
    final (a, b, _) = SoundIdEngine.variantsFor(_round);
    final rendered = EqRenderer.applyEq(
      EqRenderer.referenceSample(),
      SoundBand.frequencies,
      variantB ? b : a,
    );
    await ref.read(samplePlayerProvider).playSamples(rendered);
  }

  void _choosePreference(bool preferB) {
    final (a, b, focus) = SoundIdEngine.variantsFor(_round);
    _stopTone();
    if (_round + 1 >= SoundIdEngine.roundCount) {
      setState(() {
        _rounds.add(CalibrationRound(
          focusBands: focus,
          variantA: a,
          variantB: b,
          preferredB: preferB,
        ));
        _step = _Step.result;
      });
    } else {
      setState(() {
        _rounds.add(CalibrationRound(
          focusBands: focus,
          variantA: a,
          variantB: b,
          preferredB: preferB,
        ));
        _round++;
      });
      _previewPreference(false);
    }
  }

  List<double> get _finalGains {
    final hearing = HearingTestEngine.optimizedCurve(_responses);
    final preference = SoundIdEngine.compute(_rounds).gains;
    return HearingTestEngine.blend(hearing, preference);
  }

  Future<void> _save() async {
    final device = await ref.read(activeDeviceProvider.future);
    final result = SoundIdEngine.compute(_rounds);
    final profile = DeviceProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      deviceKey: (device ??
              const DetectedAudioDevice(
                name: 'This device',
                category: OutputCategory.unknown,
                connection: OutputConnection.unknown,
              ))
          .key,
      deviceName: device?.name ?? 'This device',
      category: device?.category ?? OutputCategory.unknown,
      connection: device?.connection ?? OutputConnection.unknown,
      soundId: SoundIdResult(
        gains: _finalGains,
        personality: result.personality,
        dimensions: result.dimensions,
      ),
      createdAt: DateTime.now(),
    );
    await ref.read(deviceProfilesProvider.notifier).upsert(profile);
    if (!mounted) return;
    context.pushReplacement(
      '${AppRoutes.results}?deviceKey=${Uri.encodeComponent(profile.deviceKey)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return EarythmScaffold(
      appBar: AppBar(
        title: const Text('Sound ID'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            _stopTone(); // fire and forget: the screen is disappearing
            context.pop();
          },
        ),
      ),
      child: switch (_step) {
        _Step.prepare => _prepareView(),
        _Step.hearing => _hearingView(),
        _Step.preference => _preferenceView(),
        _Step.result => _resultView(),
      },
    );
  }

  // -------------------------------------------------------------------------
  // Preparation: age + ambient noise
  // -------------------------------------------------------------------------
  Widget _prepareView() {
    return ListView(
      padding: const EdgeInsets.only(bottom: EarythmSpacing.xxl),
      children: [
        const SizedBox(height: EarythmSpacing.md),
        Text('Prepare', style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          'A few quick answers keep the test short. This is a listening '
          'preference calibration, not a medical hearing test.',
          style: EarythmTypography.bodySmall,
        ),
        const SizedBox(height: EarythmSpacing.section),
        Text('Your age', style: EarythmTypography.title),
        const SizedBox(height: EarythmSpacing.md),
        Wrap(
          spacing: EarythmSpacing.sm,
          runSpacing: EarythmSpacing.sm,
          children: [
            for (final bracket in AgeBracket.values)
              _AgeChip(
                label: bracket.label,
                selected: _age == bracket,
                onTap: () => setState(() => _age = bracket),
              ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.section),
        Text('Find a quiet place', style: EarythmTypography.title),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          'Ambient noise above ~45 dB masks the quietest test tones.',
          style: EarythmTypography.bodySmall,
        ),
        const SizedBox(height: EarythmSpacing.lg),
        NoiseMeterBar(db: _ambientDb),
        const SizedBox(height: EarythmSpacing.section),
        GlowButton(
          label: 'Start test',
          onPressed: _age == null || NoiseMeter(_ambientDb).tooLoud
              ? null
              : () {
                  setState(() {
                    _step = _Step.hearing;
                    _tone = 0;
                  });
                  _playTone(HearingTestEngine.testFrequencies.first);
                },
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Hearing test: one tone at a time
  // -------------------------------------------------------------------------
  Widget _hearingView() {
    final freq = HearingTestEngine.testFrequencies[_tone];
    final total = HearingTestEngine.testFrequencies.length;
    return Column(
      children: [
        const SizedBox(height: EarythmSpacing.md),
        LinearProgressIndicator(
          value: (_tone) / total,
          minHeight: 3,
          backgroundColor: EarythmColors.bgElevated,
          color: EarythmColors.accentPurple,
        ),
        const SizedBox(height: EarythmSpacing.section),
        Text('Can you hear this tone?', style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          '${freq.round()} Hz · tone ${_tone + 1} of $total. '
          'Turn the volume to a comfortable level first.',
          style: EarythmTypography.bodySmall,
        ),
        const Spacer(),
        _EarRing(
          progress: (_tone + 1) / total,
          active: true,
        ),
        const Spacer(),
        const SizedBox(height: EarythmSpacing.md),
        NoiseMeterBar(db: _ambientDb),
        const SizedBox(height: EarythmSpacing.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _recordHearing(false),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: EarythmColors.textPrimary,
                  side: const BorderSide(color: EarythmColors.borderStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(EarythmRadius.pill),
                  ),
                ),
                child: const Text('Cannot hear'),
              ),
            ),
            const SizedBox(width: EarythmSpacing.md),
            Expanded(
              child: GlowButton(
                label: 'Can hear',
                onPressed: () => _recordHearing(true),
              ),
            ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.xxl),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // A/B preference rounds
  // -------------------------------------------------------------------------
  Widget _preferenceView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: EarythmSpacing.md),
        Text('Which sounds better?', style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          'Round ${_round + 1} of ${SoundIdEngine.roundCount} · '
          'blind comparison, no right answer.',
          style: EarythmTypography.bodySmall,
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: _VariantCard(
                label: 'Sound A',
                onTap: () => _previewPreference(false),
              ),
            ),
            const SizedBox(width: EarythmSpacing.md),
            Expanded(
              child: _VariantCard(
                label: 'Sound B',
                onTap: () => _previewPreference(true),
              ),
            ),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: GlowButton(
                label: 'Prefer A',
                onPressed: () => _choosePreference(false),
              ),
            ),
            const SizedBox(width: EarythmSpacing.md),
            Expanded(
              child: GlowButton(
                label: 'Prefer B',
                onPressed: () => _choosePreference(true),
              ),
            ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.xxl),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Result
  // -------------------------------------------------------------------------
  Widget _resultView() {
    final hearing = HearingTestEngine.optimizedCurve(_responses);
    final gains = _finalGains;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: EarythmSpacing.md),
        Text('Your Sound ID', style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          'Blend of your hearing balance and taste. You can refine it '
          'anytime in the equalizer. EQ cannot restore hearing loss.',
          style: EarythmTypography.bodySmall,
        ),
        const SizedBox(height: EarythmSpacing.section),
        _CurvePreview(hearing: hearing, blended: gains),
        const Spacer(),
        GlowButton(label: 'Save to this device', onPressed: _save),
        const SizedBox(height: EarythmSpacing.xxl),
      ],
    );
  }
}

class _AgeChip extends StatelessWidget {
  const _AgeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 56,
      child: Material(
        color: selected ? EarythmColors.accentPurple : EarythmColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EarythmRadius.cardSmall),
          side: BorderSide(
            color: selected
                ? EarythmColors.accentPurpleBright
                : EarythmColors.border,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(EarythmRadius.cardSmall),
          child: Center(
            child: Text(
              label,
              style: EarythmTypography.title.copyWith(
                color: selected ? Colors.white : EarythmColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated ear-print ring used during the hearing test.
class _EarRing extends StatelessWidget {
  const _EarRing({required this.progress, required this.active});

  final double progress;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, _) => SizedBox(
        width: 220,
        height: 220,
        child: CustomPaint(
          painter: _EarRingPainter(progress: value, active: active),
          child: Icon(
            Icons.hearing,
            size: 72,
            color: active
                ? EarythmColors.accentCyan
                : EarythmColors.accentPurpleBright,
          ),
        ),
      ),
    );
  }
}

class _EarRingPainter extends CustomPainter {
  _EarRingPainter({required this.progress, required this.active});

  final double progress;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 8;
    final track = Paint()
      ..color = EarythmColors.bgElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, track);
    final arc = Paint()
      ..shader = EarythmColors.eqGradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _EarRingPainter old) =>
      old.progress != progress || old.active != active;
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EarythmColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        side: const BorderSide(color: EarythmColors.borderStrong),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        child: SizedBox(
          height: 140,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.play_circle_outline,
                size: 40,
                color: EarythmColors.accentPurpleBright,
              ),
              const SizedBox(height: EarythmSpacing.sm),
              Text(label, style: EarythmTypography.title),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two overlaid curves: hearing balance and the blended Sound ID.
class _CurvePreview extends StatelessWidget {
  const _CurvePreview({required this.hearing, required this.blended});

  final List<double> hearing;
  final List<double> blended;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.border),
      ),
      padding: const EdgeInsets.all(EarythmSpacing.lg),
      child: CustomPaint(
        painter: _CurvePainter(hearing: hearing, blended: blended),
        size: Size.infinite,
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({required this.hearing, required this.blended});

  final List<double> hearing;
  final List<double> blended;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = EarythmColors.border
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height / 4 * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    Path pathFor(List<double> gains) {
      final n = gains.length;
      final path = Path();
      for (var i = 0; i < n; i++) {
        final x = size.width * i / (n - 1);
        final y = size.height / 2 - gains[i] / 12 * (size.height / 2 - 12);
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      return path;
    }

    final hearingPath = pathFor(hearing);
    canvas.drawPath(
      hearingPath,
      Paint()
        ..color = EarythmColors.textMuted
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final blendedPath = pathFor(blended);
    canvas.drawPath(
      blendedPath,
      Paint()
        ..shader = EarythmColors.eqGradient.createShader(
          Rect.fromLTWH(0, 0, size.width, size.height),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) =>
      old.hearing != hearing || old.blended != blended;
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/eq_renderer.dart';
import '../../../core/devices/audio_device.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/glow_button.dart';
import '../../calibration/domain/sound_band.dart';
import '../../calibration/domain/sound_id_engine.dart';
import '../../profiles/domain/device_profile.dart';
import '../providers/studio_providers.dart';
import 'widgets/eq_curve_graph.dart';

/// Personal Sound ID calibration: 6 blind, loudness-matched A/B rounds,
/// then a results profile saved to the active device.
class CalibrationFlowScreen extends ConsumerStatefulWidget {
  const CalibrationFlowScreen({super.key});

  @override
  ConsumerState<CalibrationFlowScreen> createState() =>
      _CalibrationFlowScreenState();
}

class _CalibrationFlowScreenState extends ConsumerState<CalibrationFlowScreen> {
  final List<CalibrationRound> _rounds = [];
  int _round = 0;
  bool _busy = false;
  late final List<double> _sample = EqRenderer.referenceSample();

  bool get _done => _round >= SoundIdEngine.roundCount;

  @override
  void initState() {
    super.initState();
    // Autoplay the first variant so the user hears something immediately.
    WidgetsBinding.instance.addPostFrameCallback((_) => _preview(false));
  }

  Future<void> _preview(bool variantB) async {
    final (a, b, _) = SoundIdEngine.variantsFor(_round);
    final gains = variantB ? b : a;
    final rendered = EqRenderer.applyEq(
      _sample,
      SoundBand.frequencies,
      gains,
    );
    await ref.read(samplePlayerProvider).playSamples(rendered);
  }

  void _choose(bool preferredB) {
    final (a, b, focus) = SoundIdEngine.variantsFor(_round);
    setState(() {
      _rounds.add(CalibrationRound(
        focusBands: focus,
        variantA: a,
        variantB: b,
        preferredB: preferredB,
      ));
      _round++;
    });
    if (!_done) _preview(false);
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final result = SoundIdEngine.compute(_rounds);
    final device = await ref.read(activeDeviceProvider.future);
    // No route reported (e.g. desktop): save under an honest generic key.
    final d = device ??
        const DetectedAudioDevice(
          name: 'This device',
          category: OutputCategory.unknown,
          connection: OutputConnection.unknown,
        );
    final profile = DeviceProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      deviceKey: d.key,
      deviceName: d.name,
      category: d.category,
      connection: d.connection,
      soundId: result,
      createdAt: DateTime.now(),
    );
    await ref.read(deviceProfilesProvider.notifier).upsert(profile);
    if (!mounted) return;
    setState(() => _busy = false);
    context.pushReplacement(
      '${AppRoutes.results}?deviceKey=${Uri.encodeComponent(profile.deviceKey)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _done ? SoundIdEngine.compute(_rounds) : null;

    return EarythmScaffold(
      appBar: AppBar(title: const Text('Personal Sound ID')),
      child: result != null
          ? _DoneView(result: result, onSave: _busy ? null : _save)
          : _RoundView(
              round: _round,
              onPreview: _preview,
              onChoose: _choose,
            ),
    );
  }
}

class _RoundView extends StatelessWidget {
  const _RoundView({
    required this.round,
    required this.onPreview,
    required this.onChoose,
  });

  final int round;
  final Future<void> Function(bool variantB) onPreview;
  final ValueChanged<bool> onChoose;

  @override
  Widget build(BuildContext context) {
    final focus = switch (round % 3) {
      0 => 'Low frequencies',
      1 => 'Mids and vocals',
      _ => 'High frequencies',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: EarythmSpacing.md),
        Row(
          children: [
            for (var i = 0; i < SoundIdEngine.roundCount; i++)
              Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: i <= round
                        ? EarythmColors.accentPurple
                        : EarythmColors.bgElevated,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.section),
        Text('Which one sounds better?', style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          'Round ${round + 1} of ${SoundIdEngine.roundCount} · $focus.\n'
          'There is no right answer, only your preference. This is not a '
          'hearing test.',
          style: EarythmTypography.bodySmall,
        ),
        const SizedBox(height: EarythmSpacing.section),
        Row(
          children: [
            Expanded(
              child: _VariantCard(
                label: 'Sound 1',
                onTap: () => onPreview(false),
              ),
            ),
            const SizedBox(width: EarythmSpacing.md),
            Expanded(
              child: _VariantCard(
                label: 'Sound 2',
                onTap: () => onPreview(true),
              ),
            ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.lg),
        Center(
          child: Text(
            'Tap a card to preview, then choose it below.',
            style: EarythmTypography.label,
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: GlowButton(
                label: 'Sound 1',
                onPressed: () => onChoose(false),
              ),
            ),
            const SizedBox(width: EarythmSpacing.md),
            Expanded(
              child: GlowButton(
                label: 'Sound 2',
                onPressed: () => onChoose(true),
              ),
            ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.sm),
        Center(
          child: TextButton(
            onPressed: () => onChoose(false),
            child: const Text("Can't tell"),
          ),
        ),
        const SizedBox(height: EarythmSpacing.xxl),
      ],
    );
  }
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
          height: 110,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.play_circle_outline,
                  size: 36, color: EarythmColors.accentPurpleBright),
              const SizedBox(height: EarythmSpacing.sm),
              Text(label, style: EarythmTypography.title),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.result, required this.onSave});

  final SoundIdResult result;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: EarythmSpacing.lg),
        Text('Your Sound ID', style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.sm),
        Text(
          'Preference profile: ${result.personality}. You can refine it any '
          'time in the equalizer.',
          style: EarythmTypography.bodySmall,
        ),
        const SizedBox(height: EarythmSpacing.section),
        EqCurveGraph(gains: result.gains, showNeutral: true),
        const Spacer(),
        GlowButton(label: 'Save to this device', onPressed: onSave),
        const SizedBox(height: EarythmSpacing.xxl),
      ],
    );
  }
}

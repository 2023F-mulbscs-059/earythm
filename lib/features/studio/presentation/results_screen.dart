import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/eq_renderer.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/pill_chip.dart';
import '../../calibration/domain/sound_band.dart';
import '../../calibration/domain/eq_presets.dart';
import '../../profiles/domain/device_profile.dart';
import '../providers/studio_providers.dart';
import 'widgets/eq_curve_graph.dart';
import 'widgets/sound_dna_radar.dart';

/// Personal Sound results: personality, radar, editable curve, effects.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.deviceKey});

  final String deviceKey;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  List<double>? _gains;
  String _effect = 'signature';
  int _chartTab = 0;

  Future<void> _previewEffect(SoundEffect effect) async {
    final sample = EqRenderer.referenceSample();
    final rendered =
        EqRenderer.applyEq(sample, SoundBand.frequencies, effect.gains);
    await ref.read(samplePlayerProvider).playSamples(rendered);
    setState(() {
      _effect = effect.id;
      _gains = List<double>.of(effect.gains);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(deviceProfilesProvider);
    return EarythmScaffold(
      appBar: AppBar(
        title: const Text('Your Sound'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go(AppRoutes.studio),
        ),
      ),
      child: profiles.when(
        data: (list) {
          final profile = list.where((p) => p.deviceKey == widget.deviceKey);
          if (profile.isEmpty) {
            return Center(
              child: Text('Profile not found.', style: EarythmTypography.body),
            );
          }
          return _Body(
            profile: profile.first,
            gains: _gains ?? profile.first.soundId.gains,
            activeEffect: _effect,
            chartTab: _chartTab,
            onTab: (i) => setState(() => _chartTab = i),
            onGain: (i, g) => setState(() {
              final next =
                  List<double>.of(_gains ?? profile.first.soundId.gains);
              next[i] = g;
              _gains = next;
            }),
            onPreview: _previewEffect,
            onApply: () async {
              await ref.read(deviceProfilesProvider.notifier).upsert(
                    profile.first.copyWith(activeEffectId: _effect),
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Applied to this device')),
                );
              }
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
            child:
                Text('Could not load profile.', style: EarythmTypography.body)),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.profile,
    required this.gains,
    required this.activeEffect,
    required this.chartTab,
    required this.onTab,
    required this.onGain,
    required this.onPreview,
    required this.onApply,
  });

  final DeviceProfile profile;
  final List<double> gains;
  final String activeEffect;
  final int chartTab;
  final ValueChanged<int> onTab;
  final void Function(int, double) onGain;
  final ValueChanged<SoundEffect> onPreview;
  final Future<void> Function() onApply;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: EarythmSpacing.xxl),
      children: [
        Text(profile.deviceName, style: EarythmTypography.bodySmall),
        const SizedBox(height: EarythmSpacing.xs),
        Text(profile.soundId.personality, style: EarythmTypography.headline),
        const SizedBox(height: EarythmSpacing.lg),
        Center(child: SoundDnaRadar(dimensions: profile.soundId.dimensions)),
        const SizedBox(height: EarythmSpacing.section),
        Row(
          children: [
            PillChip(
              label: 'Curve',
              selected: chartTab == 0,
              onTap: () => onTab(0),
            ),
            const SizedBox(width: EarythmSpacing.sm),
            PillChip(
              label: 'Radar',
              selected: chartTab == 1,
              onTap: () => onTab(1),
            ),
          ],
        ),
        const SizedBox(height: EarythmSpacing.md),
        if (chartTab == 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EqCurveGraph(
                gains: gains,
                showNeutral: true,
                onGainChanged: onGain,
                height: 200,
              ),
              const SizedBox(height: EarythmSpacing.sm),
              Text('Drag the curve to fine-tune each band.',
                  style: EarythmTypography.label),
            ],
          )
        else
          Center(child: SoundDnaRadar(dimensions: profile.soundId.dimensions)),
        const SizedBox(height: EarythmSpacing.section),
        Text('Exclusive sound effects', style: EarythmTypography.title),
        const SizedBox(height: EarythmSpacing.md),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SoundEffects.all.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: EarythmSpacing.md),
            itemBuilder: (context, i) {
              final e = SoundEffects.all[i];
              return _EffectCard(
                effect: e,
                selected: e.id == activeEffect,
                onTap: () => onPreview(e),
              );
            },
          ),
        ),
        const SizedBox(height: EarythmSpacing.section),
        FilledButton(
          onPressed: onApply,
          style: FilledButton.styleFrom(
            backgroundColor: EarythmColors.accentPurple,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(EarythmRadius.pill),
            ),
          ),
          child: const Text('Apply to this device'),
        ),
      ],
    );
  }
}

class _EffectCard extends StatelessWidget {
  const _EffectCard({
    required this.effect,
    required this.selected,
    required this.onTap,
  });

  final SoundEffect effect;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 150,
        padding: const EdgeInsets.all(EarythmSpacing.md),
        decoration: BoxDecoration(
          color: EarythmColors.bgSurface,
          borderRadius: BorderRadius.circular(EarythmRadius.card),
          border: Border.all(
            color: selected
                ? EarythmColors.accentPurpleBright
                : EarythmColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              decoration: BoxDecoration(
                gradient: EarythmColors.eqGradient,
                borderRadius: BorderRadius.circular(EarythmRadius.control),
              ),
              child: const Icon(Icons.graphic_eq, color: Colors.white),
            ),
            const SizedBox(height: EarythmSpacing.sm),
            Text(effect.name,
                style: EarythmTypography.label
                    .copyWith(color: EarythmColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(effect.description,
                style: EarythmTypography.label.copyWith(fontSize: 10),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

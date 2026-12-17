import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/eq_renderer.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/glow_button.dart';
import '../../../shared/widgets/pill_chip.dart';
import '../../../shared/widgets/section_header.dart';
import '../../calibration/domain/eq_presets.dart';
import '../../calibration/domain/sound_band.dart';
import '../../equalizer/data/eq_settings_store.dart';
import '../providers/studio_providers.dart';
import 'widgets/band_sliders.dart';
import 'widgets/eq_curve_graph.dart';

/// Advanced equalizer: live curve, 20 presets + custom mode, sound effects
/// and A/B against the original.
class EqualizerScreen extends ConsumerStatefulWidget {
  const EqualizerScreen({super.key});

  @override
  ConsumerState<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends ConsumerState<EqualizerScreen> {
  List<double> _gains = List<double>.filled(10, 0);
  String _presetId = 'flat';
  bool _customMode = false;
  bool _bypass = false;
  bool _showingOriginal = false;
  late final List<double> _sample = EqRenderer.referenceSample();
  bool _restored = false;

  List<double> get _effectiveGains {
    if (_bypass || _showingOriginal) return List<double>.filled(10, 0);
    return _gains;
  }

  @override
  void initState() {
    super.initState();
    // Restore the last applied curve once, without rebuilding on later saves.
    ref.listenManual(eqSettingsProvider, (prev, next) {
      final value = next.value;
      if (value == null || _restored) return;
      _restored = true;
      setState(() {
        _gains = List<double>.of(value.gains);
        _presetId = value.presetId;
      });
    }, fireImmediately: true);
  }

  Future<void> _playPreview() async {
    final rendered =
        EqRenderer.applyEq(_sample, SoundBand.frequencies, _effectiveGains);
    await ref.read(samplePlayerProvider).playSamples(rendered);
  }

  Future<void> _selectPreset(SoundEffect effect) async {
    setState(() {
      _gains = List<double>.of(effect.gains);
      _presetId = effect.id;
      _customMode = false;
    });
    await ref.read(eqSettingsProvider.notifier).apply(effect.id, _gains);
    await _playPreview();
  }

  void _setGains(List<double> next) {
    setState(() {
      _gains = next;
      _presetId = 'custom:unsaved';
    });
  }

  Future<void> _saveCustom() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EarythmColors.bgElevated,
        title: Text('Save custom curve', style: EarythmTypography.title),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: EarythmTypography.body,
          decoration: const InputDecoration(hintText: 'Curve name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    await ref.read(eqSettingsProvider.notifier).saveCustom(name, _gains);
    setState(() => _presetId = 'custom:$name');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "$name"')),
      );
    }
  }

  Future<void> _compare(bool original) async {
    setState(() => _showingOriginal = original);
    await _playPreview();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(eqSettingsProvider).value;
    final customs = settings?.customCurves ?? const {};

    return EarythmScaffold(
      appBar: AppBar(
        title: const Text('Equalizer'),
        actions: [
          IconButton(
            tooltip: 'Reset to flat',
            onPressed: () => _selectPreset(SoundEffects.byId('flat')),
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: EarythmSpacing.xxl),
        children: [
          EqCurveGraph(gains: _effectiveGains, showNeutral: true),
          const SizedBox(height: EarythmSpacing.md),
          Row(
            children: [
              PillChip(
                label: 'Presets',
                selected: !_customMode,
                onTap: () => setState(() => _customMode = false),
              ),
              const SizedBox(width: EarythmSpacing.sm),
              PillChip(
                label: 'Custom',
                selected: _customMode,
                onTap: () => setState(() => _customMode = true),
              ),
              const Spacer(),
              Text('Bypass', style: EarythmTypography.label),
              Switch(
                value: _bypass,
                onChanged: (v) => setState(() => _bypass = v),
              ),
            ],
          ),
          const SizedBox(height: EarythmSpacing.md),
          if (_customMode) ...[
            BandSliders(
              gains: _gains,
              onChanged: (i, g) {
                final next = List<double>.of(_gains)..[i] = g;
                _setGains(next);
              },
            ),
            const SizedBox(height: EarythmSpacing.lg),
            GlowButton(label: 'Save custom curve', onPressed: _saveCustom),
            if (customs.isNotEmpty) ...[
              const SizedBox(height: EarythmSpacing.section),
              const SectionHeader(title: 'Saved curves'),
              Wrap(
                spacing: EarythmSpacing.sm,
                runSpacing: EarythmSpacing.sm,
                children: [
                  for (final entry in customs.entries)
                    InputChip(
                      label: Text(entry.key, style: EarythmTypography.label),
                      selected: _presetId == 'custom:${entry.key}',
                      onSelected: (_) async {
                        setState(() {
                          _gains = List<double>.of(entry.value);
                          _presetId = 'custom:${entry.key}';
                        });
                        await ref
                            .read(eqSettingsProvider.notifier)
                            .apply(_presetId, _gains);
                        await _playPreview();
                      },
                      onDeleted: () => ref
                          .read(eqSettingsProvider.notifier)
                          .deleteCustom(entry.key),
                      backgroundColor: EarythmColors.bgSurface,
                      side: const BorderSide(color: EarythmColors.borderStrong),
                    ),
                ],
              ),
            ],
          ] else ...[
            const SizedBox(height: EarythmSpacing.lg),
            GlowButton(label: 'Preview this preset', onPressed: _playPreview),
            const SizedBox(height: EarythmSpacing.section),
            const SectionHeader(title: '20 calibrations'),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisExtent: 64,
                crossAxisSpacing: EarythmSpacing.sm,
                mainAxisSpacing: EarythmSpacing.sm,
              ),
              itemCount: SoundEffects.all.length,
              itemBuilder: (context, i) {
                final e = SoundEffects.all[i];
                return _PresetCard(
                  effect: e,
                  selected: e.id == _presetId,
                  onTap: () => _selectPreset(e),
                );
              },
            ),
          ],
          const SizedBox(height: EarythmSpacing.section),
          const SectionHeader(title: 'A/B compare'),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _compare(true),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: _showingOriginal
                        ? EarythmColors.textPrimary
                        : EarythmColors.textSecondary,
                    side: BorderSide(
                      color: _showingOriginal
                          ? EarythmColors.accentCyan
                          : EarythmColors.borderStrong,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(EarythmRadius.pill),
                    ),
                  ),
                  child: const Text('A · Original'),
                ),
              ),
              const SizedBox(width: EarythmSpacing.md),
              Expanded(
                child: FilledButton(
                  onPressed: () => _compare(false),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: EarythmColors.accentPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(EarythmRadius.pill),
                    ),
                  ),
                  child: const Text('B · Personalized'),
                ),
              ),
            ],
          ),
          const SizedBox(height: EarythmSpacing.sm),
          Text(
            'Both sides play the same sample from the start with RMS '
            'loudness matching, so you compare tone, not volume.',
            style: EarythmTypography.label,
          ),
        ],
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.effect,
    required this.selected,
    required this.onTap,
  });

  final SoundEffect effect;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(EarythmRadius.cardSmall),
      padding: const EdgeInsets.symmetric(
        horizontal: EarythmSpacing.md,
        vertical: EarythmSpacing.sm,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  effect.name,
                  style: EarythmTypography.label.copyWith(
                    color: EarythmColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  effect.description,
                  style: EarythmTypography.label.copyWith(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: selected ? 1 : 0,
            child: const Icon(
              Icons.check_circle,
              size: 18,
              color: EarythmColors.accentCyan,
            ),
          ),
        ],
      ),
    );
  }
}

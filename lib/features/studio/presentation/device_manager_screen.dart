import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/devices/audio_device.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/states/empty_state.dart';
import '../providers/studio_providers.dart';

/// Device dashboard: active output, detected devices and saved profiles.
class DeviceManagerScreen extends ConsumerWidget {
  const DeviceManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(activeDeviceProvider);
    final profiles = ref.watch(deviceProfilesProvider);

    return EarythmScaffold(
      appBar: AppBar(title: const Text('Device Manager')),
      child: ListView(
        padding: const EdgeInsets.only(bottom: EarythmSpacing.xxl),
        children: [
          Text(
            'Detection reads the active audio route from the OS. Bluetooth '
            'pairing is never scanned or changed by EARYTHM.',
            style: EarythmTypography.bodySmall,
          ),
          const SizedBox(height: EarythmSpacing.lg),
          device.when(
            data: (d) => _ActiveDevice(device: d),
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (e, _) => Text('Could not read the audio route.',
                style: EarythmTypography.bodySmall),
          ),
          const SizedBox(height: EarythmSpacing.section),
          Text('Saved device profiles', style: EarythmTypography.title),
          const SizedBox(height: EarythmSpacing.md),
          profiles.when(
            data: (list) => list.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: EarythmSpacing.xxl),
                    child: EmptyState(
                      icon: Icons.headphones_outlined,
                      title: 'No device profiles',
                      message:
                          'Calibrate a device from the Studio to save one.',
                    ),
                  )
                : Column(
                    children: [
                      for (final p in list)
                        Dismissible(
                          key: ValueKey(p.deviceKey),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) async {
                            return await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Remove profile?'),
                                    content: Text(
                                      'The calibration for ${p.deviceName} '
                                      'will be deleted.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Remove'),
                                      ),
                                    ],
                                  ),
                                ) ??
                                false;
                          },
                          onDismissed: (_) => ref
                              .read(deviceProfilesProvider.notifier)
                              .remove(p.deviceKey),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding:
                                const EdgeInsets.only(right: EarythmSpacing.xl),
                            color: EarythmColors.danger.withValues(alpha: 0.2),
                            child: const Icon(Icons.delete_outline,
                                color: EarythmColors.danger),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(
                                bottom: EarythmSpacing.sm),
                            padding: const EdgeInsets.all(EarythmSpacing.md),
                            decoration: BoxDecoration(
                              color: EarythmColors.bgSurface,
                              borderRadius: BorderRadius.circular(
                                  EarythmRadius.cardSmall),
                              border: Border.all(color: EarythmColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.graphic_eq,
                                    color: EarythmColors.accentCyan),
                                const SizedBox(width: EarythmSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(p.deviceName,
                                          style: EarythmTypography.body),
                                      Text(
                                        '${p.soundId.personality} · '
                                        '${p.category.label}',
                                        style: EarythmTypography.label,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (e, _) => Text('Could not load profiles.',
                style: EarythmTypography.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _ActiveDevice extends ConsumerWidget {
  const _ActiveDevice({required this.device});

  final DetectedAudioDevice? device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = device;
    return Container(
      padding: const EdgeInsets.all(EarythmSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            EarythmColors.accentPurple.withValues(alpha: 0.18),
            EarythmColors.accentCyan.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Active audio output', style: EarythmTypography.label),
          const SizedBox(height: EarythmSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(d?.name ?? 'No output detected',
                    style: EarythmTypography.title),
              ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: () => ref.invalidate(activeDeviceProvider),
                icon: const Icon(Icons.refresh,
                    color: EarythmColors.textSecondary),
              ),
            ],
          ),
          if (d != null) ...[
            Text(
              '${d.category.label} · ${d.connection.name}',
              style: EarythmTypography.bodySmall,
            ),
            const SizedBox(height: EarythmSpacing.sm),
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: EarythmColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text('Connected', style: EarythmTypography.label),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

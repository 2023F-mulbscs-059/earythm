import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/devices/audio_device.dart';
import '../../../core/devices/device_icons.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/section_header.dart';
import '../../profiles/domain/device_profile.dart';
import '../providers/studio_providers.dart';

/// Smart Audio Studio hub: active device, Sound ID, effects, saved profiles.
class StudioScreen extends ConsumerWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(activeDeviceProvider);
    final profiles = ref.watch(deviceProfilesProvider);

    return EarythmScaffold(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: EarythmSpacing.xl),
        children: [
          Text('Studio', style: EarythmTypography.headline),
          const SizedBox(height: EarythmSpacing.sm),
          Text(
            'Your headphones. Your sound. Your personal music experience.',
            style: EarythmTypography.bodySmall,
          ),
          const SizedBox(height: EarythmSpacing.section),
          const SectionHeader(title: 'Active output'),
          device.when(
            data: (d) => _DeviceCard(device: d),
            loading: () => const _LoadingCard(),
            error: (e, _) => _DeviceCard(
                device: null, error: 'Could not read the audio route.'),
          ),
          const SizedBox(height: EarythmSpacing.section),
          const SectionHeader(title: 'Personal Sound ID'),
          _ActionTile(
            icon: Icons.hearing_outlined,
            title: 'Sound ID calibration',
            subtitle: 'Age, hearing balance, then 6 blind A/B rounds.',
            onTap: () => context.push(AppRoutes.soundId),
          ),
          const SizedBox(height: EarythmSpacing.sm),
          _ActionTile(
            icon: Icons.compare_arrows,
            title: 'Quick preference calibration',
            subtitle: 'Just the 6 A/B rounds, no hearing test.',
            onTap: () => context.push(AppRoutes.calibrate),
          ),
          const SizedBox(height: EarythmSpacing.sm),
          _ActionTile(
            icon: Icons.equalizer,
            title: 'Equalizer & effects',
            subtitle: '10-band curve, macros and sound effects.',
            onTap: () => context.push(AppRoutes.effects),
          ),
          const SizedBox(height: EarythmSpacing.section),
          SectionHeader(
            title: 'Saved calibrations',
            actionLabel: 'Devices',
            onAction: () => context.push(AppRoutes.devices),
          ),
          profiles.when(
            data: (list) => list.isEmpty
                ? _Hint(
                    text: 'No saved profiles yet. Calibrate once and it is '
                        'saved to this device automatically.',
                  )
                : Column(
                    children: [
                      for (final p in list.take(3)) _ProfileRow(profile: p),
                    ],
                  ),
            loading: () => const _LoadingCard(),
            error: (e, _) => _Hint(text: 'Could not load saved profiles.'),
          ),
        ],
      ),
    );
  }
}

class _DeviceCard extends ConsumerWidget {
  const _DeviceCard({required this.device, this.error});

  final DetectedAudioDevice? device;
  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = device;
    return Container(
      padding: const EdgeInsets.all(EarythmSpacing.lg),
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: EarythmColors.accentPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(EarythmRadius.cardSmall),
                ),
                child: Icon(_iconFor(d?.category),
                    color: EarythmColors.accentPurpleBright),
              ),
              const SizedBox(width: EarythmSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d?.name ?? 'No output detected',
                        style: EarythmTypography.title),
                    const SizedBox(height: 2),
                    Text(
                      d == null
                          ? (error ?? 'Connect headphones and refresh.')
                          : '${d.category.label} · ${_connectionLabel(d.connection)}',
                      style: EarythmTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh device',
                onPressed: () => ref.invalidate(activeDeviceProvider),
                icon: const Icon(Icons.refresh,
                    size: 20, color: EarythmColors.textSecondary),
              ),
            ],
          ),
          if (d != null) ...[
            const SizedBox(height: EarythmSpacing.md),
            Row(
              children: [
                const _StatusDot(color: EarythmColors.success),
                const SizedBox(width: 6),
                Text('Connected', style: EarythmTypography.label),
                const Spacer(),
                if (d.sampleRate != null)
                  Text('${d.sampleRate} Hz', style: EarythmTypography.mono),
              ],
            ),
          ],
          const SizedBox(height: EarythmSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  d == null ? null : () => context.push(AppRoutes.calibrate),
              style: OutlinedButton.styleFrom(
                foregroundColor: EarythmColors.textPrimary,
                side: const BorderSide(color: EarythmColors.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(EarythmRadius.pill),
                ),
                minimumSize: const Size.fromHeight(44),
              ),
              icon: const Icon(Icons.tune, size: 18),
              label: const Text('Calibrate for this device'),
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(OutputCategory? category) =>
      iconForCategory(category);

  static String _connectionLabel(OutputConnection c) => connectionLabel(c);
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EarythmColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        side: const BorderSide(color: EarythmColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        minTileHeight: 68,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EarythmRadius.card),
        ),
        leading: Icon(icon, color: EarythmColors.accentPurpleBright),
        title: Text(title, style: EarythmTypography.title),
        subtitle: Text(subtitle, style: EarythmTypography.bodySmall),
        trailing: const Icon(Icons.chevron_right,
            color: EarythmColors.textMuted, size: 20),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.profile});

  final DeviceProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: EarythmSpacing.sm),
      padding: const EdgeInsets.all(EarythmSpacing.md),
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.cardSmall),
        border: Border.all(color: EarythmColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.graphic_eq,
              color: EarythmColors.accentCyan, size: 20),
          const SizedBox(width: EarythmSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.deviceName, style: EarythmTypography.body),
                Text(profile.soundId.personality,
                    style: EarythmTypography.label),
              ],
            ),
          ),
          Text(profile.category.label, style: EarythmTypography.mono),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.border),
      ),
      child: const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(EarythmSpacing.lg),
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.border),
      ),
      child: Text(text, style: EarythmTypography.bodySmall),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EarythmScaffold(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: EarythmSpacing.xl),
        children: [
          Text('Settings', style: EarythmTypography.headline),
          const SizedBox(height: EarythmSpacing.section),
          // Rows without a destination are shown without a chevron so they
          // never look tappable before they exist.
          const _Section(title: 'Library', items: [
            _Item(icon: Icons.folder_outlined, label: 'Music folders'),
            _Item(icon: Icons.refresh, label: 'Rescan library'),
          ]),
          _Section(title: 'Sound', items: [
            _Item(
              icon: Icons.headphones_outlined,
              label: 'Device profiles',
              onTap: () => context.push(AppRoutes.devices),
            ),
            _Item(
              icon: Icons.equalizer,
              label: 'Equalizer & effects',
              onTap: () => context.push(AppRoutes.effects),
            ),
          ]),
          const _Section(title: 'About', items: [
            _Item(icon: Icons.shield_outlined, label: 'Privacy policy'),
            _Item(
              icon: Icons.info_outline,
              label: 'EARYTHM',
              trailing: '0.1.0',
            ),
            _Item(
              icon: Icons.lock_outline,
              label: 'Your data stays on this device',
            ),
          ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});

  final String title;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: EarythmSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: EarythmSpacing.sm),
            child: Text(title.toUpperCase(), style: EarythmTypography.label),
          ),
          // Material (not a colored Container) so ListTile ink is visible.
          Material(
            color: EarythmColors.bgSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(EarythmRadius.card),
              side: const BorderSide(color: EarythmColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  items[i],
                  if (i < items.length - 1)
                    const Divider(indent: 52, endIndent: EarythmSpacing.lg),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tappable = onTap != null;
    return ListTile(
      minTileHeight: 56,
      onTap: onTap,
      leading: Icon(icon, size: 20, color: EarythmColors.textSecondary),
      title: Text(label, style: EarythmTypography.body),
      trailing: !tappable
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailing != null)
                  Text(trailing!, style: EarythmTypography.mono),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: EarythmColors.textMuted,
                ),
              ],
            ),
    );
  }
}

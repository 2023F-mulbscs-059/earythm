import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../shared/widgets/glass_card.dart';

/// Bottom navigation shell: Home, Library, Calibration, Settings.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    (path: AppRoutes.home, icon: Icons.home_outlined, active: Icons.home),
    (
      path: AppRoutes.library,
      icon: Icons.library_music_outlined,
      active: Icons.library_music
    ),
    (
      path: AppRoutes.studio,
      icon: Icons.graphic_eq_outlined,
      active: Icons.graphic_eq
    ),
    (
      path: AppRoutes.settings,
      icon: Icons.settings_outlined,
      active: Icons.settings
    ),
  ];

  int _indexFor(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _destinations.indexWhere((d) => location.startsWith(d.path));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final index = _indexFor(context);
    return Scaffold(
      backgroundColor: EarythmColors.bgBase,
      body: child,
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          EarythmSpacing.lg,
          0,
          EarythmSpacing.lg,
          EarythmSpacing.md,
        ),
        child: GlassCard(
          borderRadius: BorderRadius.circular(EarythmRadius.pill),
          padding: const EdgeInsets.symmetric(vertical: EarythmSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _destinations.length; i++)
                _NavItem(
                  icon: i == index
                      ? _destinations[i].active
                      : _destinations[i].icon,
                  selected: i == index,
                  onTap: () => context.go(_destinations[i].path),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 32,
      child: SizedBox(
        width: 64,
        height: 48,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 48,
            height: 32,
            decoration: BoxDecoration(
              color: selected
                  ? EarythmColors.accentPurple.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(EarythmRadius.pill),
            ),
            child: Icon(
              icon,
              size: 24,
              color: selected
                  ? EarythmColors.accentPurpleBright
                  : EarythmColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

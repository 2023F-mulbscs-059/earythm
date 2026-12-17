import 'package:flutter/material.dart';

import '../../core/theme/earythm_colors.dart';
import '../../core/theme/earythm_spacing.dart';
import '../../core/theme/earythm_typography.dart';

/// Selectable pill used for categories, filters and tabs.
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EarythmRadius.pill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(
            horizontal: EarythmSpacing.lg,
            vertical: EarythmSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? EarythmColors.accentPurple.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(EarythmRadius.pill),
            border: Border.all(
              color: selected
                  ? EarythmColors.accentPurpleBright
                  : EarythmColors.borderStrong,
            ),
          ),
          child: Text(
            label,
            style: EarythmTypography.label.copyWith(
              color: selected
                  ? EarythmColors.textPrimary
                  : EarythmColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

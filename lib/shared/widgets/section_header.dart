import 'package:flutter/material.dart';

import '../../core/theme/earythm_colors.dart';
import '../../core/theme/earythm_spacing.dart';
import '../../core/theme/earythm_typography.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: EarythmSpacing.md),
      child: Row(
        children: [
          Expanded(child: Text(title, style: EarythmTypography.title)),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: EarythmColors.accentPurpleBright,
                textStyle: EarythmTypography.label,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

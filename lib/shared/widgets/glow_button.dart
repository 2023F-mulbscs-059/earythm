import 'package:flutter/material.dart';

import '../../core/theme/earythm_colors.dart';
import '../../core/theme/earythm_spacing.dart';
import '../../core/theme/earythm_typography.dart';

/// Primary call-to-action: purple fill, no shadow (design system rule).
class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.label,
    this.onPressed,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: SizedBox(
        width: expanded ? double.infinity : null,
        height: 52,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: EarythmColors.accentPurple,
            foregroundColor: Colors.white,
            disabledBackgroundColor: EarythmColors.accentPurple,
            disabledForegroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(EarythmRadius.pill),
            ),
            textStyle: EarythmTypography.title.copyWith(fontSize: 15),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

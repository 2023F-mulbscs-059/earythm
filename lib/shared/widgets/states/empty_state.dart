import 'package:flutter/material.dart';

import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(EarythmSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: EarythmColors.bgSurface,
                shape: BoxShape.circle,
                border: Border.all(color: EarythmColors.border),
              ),
              child: Icon(icon, size: 32, color: EarythmColors.textSecondary),
            ),
            const SizedBox(height: EarythmSpacing.xl),
            Text(
              title,
              style: EarythmTypography.title,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: EarythmSpacing.sm),
              Text(
                message!,
                style: EarythmTypography.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: EarythmSpacing.xxl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../core/theme/gradient_bars.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/states/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EarythmScaffold(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: EarythmSpacing.xl),
        children: [
          Text('Welcome', style: EarythmTypography.bodySmall),
          const SizedBox(height: EarythmSpacing.xs),
          Text('What are we hearing?', style: EarythmTypography.headline),
          const SizedBox(height: EarythmSpacing.section),
          const SectionHeader(title: 'Continue listening'),
          const _Card(
            child: EmptyState(
              icon: Icons.music_note_outlined,
              title: 'Nothing playing yet',
              message: 'Songs you play will appear here.',
            ),
          ),
          const SizedBox(height: EarythmSpacing.section),
          const SectionHeader(title: 'Explore your sound'),
          _Card(
            onTap: () => context.go(AppRoutes.studio),
            child: const Padding(
              padding: EdgeInsets.all(EarythmSpacing.lg),
              child: Row(
                children: [
                  _MiniCurve(),
                  SizedBox(width: EarythmSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Smart Audio Studio',
                            style: EarythmTypography.title),
                        SizedBox(height: EarythmSpacing.xs),
                        Text(
                          'Calibrate, shape and save your sound.',
                          style: EarythmTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right,
                      color: EarythmColors.textMuted, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EarythmColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        side: const BorderSide(color: EarythmColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: child,
      ),
    );
  }
}

/// Small decorative EQ preview using the shared brand mark.
class _MiniCurve extends StatelessWidget {
  const _MiniCurve();

  @override
  Widget build(BuildContext context) {
    return const GradientBars(
      heights: [10, 18, 30, 22, 14, 26, 12],
      width: 6,
      gap: 4,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/earythm_colors.dart';
import '../../../../core/theme/earythm_spacing.dart';
import '../../../../core/theme/earythm_typography.dart';
import '../../domain/hearing_test_engine.dart';

/// Color-graded ambient noise meter (green / yellow / red), 0..60+ dB.
///
/// Reads an already-measured value; [NoiseMeter] decides the verdict.
class NoiseMeterBar extends StatelessWidget {
  const NoiseMeterBar({super.key, required this.db});

  final double db;

  @override
  Widget build(BuildContext context) {
    final meter = NoiseMeter(db);
    final color = meter.tooLoud
        ? EarythmColors.danger
        : meter.borderline
            ? EarythmColors.warning
            : EarythmColors.success;

    return Semantics(
      label: 'Ambient noise ${db.round()} decibels. ${meter.verdict}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(EarythmRadius.pill),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      return Stack(
                        children: [
                          Container(
                              height: 10, color: EarythmColors.bgElevated),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 10,
                            width: w * meter.fraction,
                            decoration: BoxDecoration(color: color),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: EarythmSpacing.md),
              SizedBox(
                width: 56,
                child: Text(
                  '${db.round()} dB',
                  style: EarythmTypography.mono.copyWith(color: color),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: EarythmSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 dB', style: EarythmTypography.label),
              Text('quiet < 40', style: EarythmTypography.label),
              Text('60+ dB', style: EarythmTypography.label),
            ],
          ),
          const SizedBox(height: EarythmSpacing.sm),
          Text(meter.verdict, style: EarythmTypography.bodySmall),
        ],
      ),
    );
  }
}

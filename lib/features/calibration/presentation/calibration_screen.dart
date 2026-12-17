import 'package:flutter/material.dart';

import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/glow_button.dart';

/// Calibration Studio entry. The curve editor is enabled once the audio
/// engine is wired; the button stays disabled until then so it never
/// pretends to do something.
class CalibrationScreen extends StatelessWidget {
  const CalibrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EarythmScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: EarythmSpacing.xl),
          Text('Calibration Studio', style: EarythmTypography.headline),
          const SizedBox(height: EarythmSpacing.sm),
          Text(
            'Shape how your music sounds. Taste calibration, '
            'not a hearing test.',
            style: EarythmTypography.bodySmall,
          ),
          const SizedBox(height: EarythmSpacing.section),
          const _PreviewCurve(),
          const Spacer(),
          GlowButton(
            label: 'Start tuning',
            onPressed: null, // enabled when the audio engine lands
          ),
          const SizedBox(height: EarythmSpacing.sm),
          Center(
            child: Text(
              'Available once audio playback is connected.',
              style: EarythmTypography.label,
            ),
          ),
          const SizedBox(height: EarythmSpacing.xxl),
        ],
      ),
    );
  }
}

/// Static preview of the signature gradient curve.
class _PreviewCurve extends StatelessWidget {
  const _PreviewCurve();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.border),
      ),
      padding: const EdgeInsets.all(EarythmSpacing.lg),
      child: CustomPaint(painter: _FlatCurvePainter()),
    );
  }
}

class _FlatCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = EarythmColors.border
      ..strokeWidth = 1;
    for (var i = 1; i < 5; i++) {
      final y = size.height / 5 * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final y = size.height / 2;
    final rect = Rect.fromLTWH(0, y, size.width, 1);
    final fill = Paint()
      ..shader = EarythmColors.eqGradient.createShader(rect)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), fill);
  }

  @override
  bool shouldRepaint(covariant _FlatCurvePainter oldDelegate) => false;
}

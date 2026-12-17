import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/earythm_colors.dart';
import '../../../../core/theme/earythm_spacing.dart';
import '../../../../features/calibration/domain/sound_band.dart';

/// Frequency-response graph: grid, optional neutral baseline, gradient-filled
/// personalized curve with draggable band nodes.
class EqCurveGraph extends StatelessWidget {
  const EqCurveGraph({
    super.key,
    required this.gains,
    this.showNeutral = false,
    this.onGainChanged,
    this.height = 180,
  });

  final List<double> gains;
  final bool showNeutral;

  /// Two positional arguments: band index and gain in dB.
  final void Function(int index, double gain)? onGainChanged;
  final double height;

  static const _minFreq = 31.0;
  static const _maxFreq = 16000.0;
  static const _maxDb = 12.0;

  double _xFor(double freq, double width) =>
      (math.log(freq / _minFreq) / math.log(_maxFreq / _minFreq)) * width;

  double _yFor(double gainDb, double h) =>
      h / 2 - (gainDb / _maxDb) * (h / 2 - 8);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: EarythmColors.bgSurface,
        borderRadius: BorderRadius.circular(EarythmRadius.card),
        border: Border.all(color: EarythmColors.border),
      ),
      padding: const EdgeInsets.all(EarythmSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return GestureDetector(
            onPanUpdate: onGainChanged == null
                ? null
                : (details) {
                    final local = details.localPosition;
                    var best = 0;
                    var bestDist = double.infinity;
                    for (var i = 0; i < SoundBand.bands.length; i++) {
                      final dx =
                          (_xFor(SoundBand.bands[i].frequencyHz, w) - local.dx)
                              .abs();
                      if (dx < bestDist) {
                        bestDist = dx;
                        best = i;
                      }
                    }
                    if (bestDist > 40) return;
                    final gain = ((h / 2 - local.dy) / (h / 2 - 8) * _maxDb)
                        .clamp(-12.0, 12.0);
                    onGainChanged!(best, gain);
                  },
            child: CustomPaint(
              size: Size(w, h),
              painter: _CurvePainter(
                gains: gains,
                showNeutral: showNeutral,
                xFor: (f) => _xFor(f, w),
                yFor: (g) => _yFor(g, h),
                height: h,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({
    required this.gains,
    required this.showNeutral,
    required this.xFor,
    required this.yFor,
    required this.height,
  });

  final List<double> gains;
  final bool showNeutral;
  final double Function(double freq) xFor;
  final double Function(double gain) yFor;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = EarythmColors.border
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height / 4 * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (final f in [62.0, 250.0, 1000.0, 4000.0]) {
      final x = xFor(f);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }

    final neutralY = yFor(0);
    if (showNeutral) {
      final neutral = Paint()
        ..color = EarythmColors.textMuted
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(0, neutralY),
        Offset(size.width, neutralY),
        neutral,
      );
    }

    final points = <Offset>[
      for (var i = 0; i < gains.length; i++)
        Offset(xFor(SoundBand.bands[i].frequencyHz), yFor(gains[i])),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final midX = (prev.dx + cur.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, neutralY)
      ..lineTo(points.first.dx, neutralY)
      ..close();
    // Soft gradient fill under the curve.
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = EarythmColors.eqGradient.createShader(
          Rect.fromLTWH(0, 0, size.width, size.height),
        )
        ..color = EarythmColors.accentPurple.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );

    final strokePaint = Paint()
      ..shader = EarythmColors.eqGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      )
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, strokePaint);

    for (final pt in points) {
      canvas.drawCircle(
        pt,
        3.5,
        Paint()..color = EarythmColors.textPrimary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) =>
      old.gains != gains || old.showNeutral != showNeutral;
}

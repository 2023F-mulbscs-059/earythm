import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/earythm_colors.dart';
import '../../../../core/theme/earythm_typography.dart';

/// Six-axis radar for the sound personality fingerprint.
class SoundDnaRadar extends StatelessWidget {
  const SoundDnaRadar({
    super.key,
    required this.dimensions,
    this.size = 220,
  });

  /// Values in 0..1, in display order.
  final Map<String, double> dimensions;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Sound personality radar: ${_summary()}',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _RadarPainter(dimensions)),
      ),
    );
  }

  String _summary() => dimensions.entries
      .map((e) => '${e.key} ${(e.value * 100).round()} percent')
      .join(', ');
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.dimensions);

  final Map<String, double> dimensions;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 28;
    final values = dimensions.values.toList();
    final n = values.length;

    Offset point(int i, double r) {
      final angle = -math.pi / 2 + 2 * math.pi * i / n;
      return center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    }

    final gridPaint = Paint()
      ..color = EarythmColors.borderStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var ring = 1; ring <= 4; ring++) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = point(i, radius * ring / 4);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, point(i, radius), gridPaint);
    }

    final shape = Path();
    for (var i = 0; i < n; i++) {
      final p = point(i, radius * values[i].clamp(0.0, 1.0));
      i == 0 ? shape.moveTo(p.dx, p.dy) : shape.lineTo(p.dx, p.dy);
    }
    shape.close();

    // Fill uses translucent gradient stops, not a color: setting `color`
    // after `shader` is ignored by the paint, which made the fill opaque.
    canvas.drawPath(
      shape,
      Paint()
        ..shader = LinearGradient(
          colors: [
            EarythmColors.accentPurple.withValues(alpha: 0.35),
            EarythmColors.accentCyan.withValues(alpha: 0.25),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      shape,
      Paint()
        ..shader = EarythmColors.eqGradient.createShader(
          Rect.fromCircle(center: center, radius: radius),
        )
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    final keys = dimensions.keys.toList();
    for (var i = 0; i < n; i++) {
      final labelPos = point(i, radius + 16);
      final painter = TextPainter(
        text: TextSpan(
          text: keys[i],
          style: EarythmTypography.label,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        labelPos - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.dimensions != dimensions;
}

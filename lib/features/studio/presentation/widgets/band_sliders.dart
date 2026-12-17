import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/earythm_colors.dart';
import '../../../../core/theme/earythm_spacing.dart';
import '../../../../core/theme/earythm_typography.dart';
import '../../../calibration/domain/sound_band.dart';

/// Ten vertical band sliders with mono frequency labels.
class BandSliders extends StatelessWidget {
  const BandSliders({
    super.key,
    required this.gains,
    required this.onChanged,
    this.maxDb = 12,
  });

  final List<double> gains;
  final void Function(int index, double gain) onChanged;
  final double maxDb;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < SoundBand.bands.length; i++)
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${gains[i] >= 0 ? '+' : ''}${gains[i].toStringAsFixed(1)}',
                    style: EarythmTypography.mono.copyWith(fontSize: 9),
                  ),
                  Expanded(
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          trackHeight: 3,
                          showValueIndicator: ShowValueIndicator.never,
                        ),
                        child: Slider(
                          value: gains[i].clamp(-maxDb, maxDb),
                          min: -maxDb,
                          max: maxDb,
                          onChanged: (v) => onChanged(i, v),
                          semanticFormatterCallback: (v) =>
                              '${SoundBand.bands[i].shortLabel} Hz, '
                              '${v.toStringAsFixed(1)} dB',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: EarythmSpacing.xs),
                  Text(
                    SoundBand.bands[i].shortLabel,
                    style: EarythmTypography.mono.copyWith(fontSize: 9),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Macro knobs that move band groups with fixed curves.
class MacroKnobs extends StatelessWidget {
  const MacroKnobs({
    super.key,
    required this.gains,
    required this.onChanged,
  });

  final List<double> gains;
  final void Function(List<double> newGains) onChanged;

  static const _groups = {
    'Bass': [0, 1, 2],
    'Mid': [3, 4],
    'Treble': [7, 8, 9],
    'Vocal': [5, 6],
  };

  double _macroValue(List<int> bands) =>
      bands.map((i) => gains[i]).reduce((a, b) => a + b) / bands.length;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final entry in _groups.entries)
          _Knob(
            label: entry.key,
            value: _macroValue(entry.value),
            onChanged: (v) {
              final next = List<double>.of(gains);
              for (final i in entry.value) {
                next[i] = v;
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: GestureDetector(
            onVerticalDragUpdate: (d) =>
                onChanged((value - d.delta.dy / 8).clamp(-12.0, 12.0)),
            child: CustomPaint(
              painter: _KnobPainter(
                value: value.clamp(-12.0, 12.0) / 12,
              ),
            ),
          ),
        ),
        const SizedBox(height: EarythmSpacing.xs),
        Text(label, style: EarythmTypography.label),
      ],
    );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter({required this.value});

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    const start = 2.3;
    const sweep = 4.7;

    final track = Paint()
      ..color = EarythmColors.bgElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      track,
    );

    final normalized = (value + 1) / 2;
    final active = Paint()
      ..shader = EarythmColors.eqGradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep * normalized,
      false,
      active,
    );

    final angle = start + sweep * normalized;
    final dot =
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
    canvas.drawCircle(dot, 4, Paint()..color = EarythmColors.textPrimary);
  }

  @override
  bool shouldRepaint(covariant _KnobPainter old) => old.value != value;
}

import 'package:flutter/material.dart';

import 'earythm_colors.dart';

/// Equalizer-style bar mark filled with the signature gradient.
///
/// Used by the splash and other brand moments. Heights are arbitrary units.
class GradientBars extends StatelessWidget {
  const GradientBars({
    super.key,
    this.heights = const [26, 40, 18, 52, 34, 22, 44],
    this.width = 6,
    this.gap = 6,
  });

  final List<double> heights;
  final double width;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final h in heights)
          Container(
            width: width,
            height: h,
            margin: EdgeInsets.symmetric(horizontal: gap / 2),
            decoration: BoxDecoration(
              gradient: EarythmColors.eqGradient,
              borderRadius: BorderRadius.circular(width / 2),
            ),
          ),
      ],
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/earythm_colors.dart';
import '../../core/theme/earythm_spacing.dart';

/// Frosted-glass surface: translucent fill + backdrop blur.
///
/// Use sparingly (design system rule): floating bars, sheets and overlays.
/// Never stack more than two glass layers on one screen.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.blur = 18,
    this.borderRadius,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final double blur;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(EarythmRadius.card);
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: EarythmColors.bgElevated.withValues(alpha: 0.55),
        borderRadius: radius,
        border: Border.all(color: EarythmColors.borderStrong),
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: onTap == null
            ? content
            : Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: radius,
                  child: content,
                ),
              ),
      ),
    );
  }
}

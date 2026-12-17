import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../core/theme/gradient_bars.dart';

/// Brand splash. Holds for 1.2 s while app services initialize,
/// then routes to onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _timer = Timer(const Duration(milliseconds: 1200), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    context.go(AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EarythmColors.bgBase,
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOut,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Waveform mark drawn with real bars, not an icon font.
              const GradientBars(),
              const SizedBox(height: EarythmSpacing.xxl),
              Text('EARYTHM',
                  style: EarythmTypography.headline.copyWith(
                    letterSpacing: 6,
                  )),
              const SizedBox(height: EarythmSpacing.sm),
              Text(
                'Your music. Your ears. Your rhythm.',
                style: EarythmTypography.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

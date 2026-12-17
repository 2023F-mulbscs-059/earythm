import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/glow_button.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;
}

/// Three value-proposition pages, then into the app shell.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardingPage(
      title: 'Your music,\nyour signature.',
      body: 'EARYTHM shapes how your downloaded music sounds, '
          'tuned to your taste, not a factory default.',
      icon: Icons.graphic_eq,
    ),
    _OnboardingPage(
      title: 'Discover\nyour sound profile.',
      body: 'A short, blind comparison builds an initial profile '
          'from what you actually prefer hearing.',
      icon: Icons.hearing_outlined,
    ),
    _OnboardingPage(
      title: 'Tune it\nexactly.',
      body: 'Fine-tune with a real 10-band equalizer, save profiles '
          'per headphone, and compare A/B at the same moment.',
      icon: Icons.tune,
    ),
  ];

  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _pages.length - 1) {
      context.go(AppRoutes.home);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      backgroundColor: EarythmColors.bgBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: EarythmSpacing.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go(AppRoutes.home),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: EarythmColors.textSecondary,
                  ),
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final page = _pages[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: EarythmColors.bgSurface,
                            borderRadius:
                                BorderRadius.circular(EarythmRadius.cardLarge),
                            border: Border.all(color: EarythmColors.border),
                          ),
                          child: Icon(
                            page.icon,
                            size: 44,
                            color: EarythmColors.accentPurpleBright,
                          ),
                        ),
                        const SizedBox(height: EarythmSpacing.section),
                        Text(page.title, style: EarythmTypography.displayL),
                        const SizedBox(height: EarythmSpacing.lg),
                        Text(page.body, style: EarythmTypography.body),
                      ],
                    );
                  },
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: i == _index
                            ? EarythmColors.accentPurple
                            : EarythmColors.borderStrong,
                        borderRadius: BorderRadius.circular(EarythmRadius.pill),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: EarythmSpacing.xxl),
              GlowButton(
                  label: isLast ? 'Get started' : 'Next', onPressed: _next),
              const SizedBox(height: EarythmSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

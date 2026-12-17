import 'package:earythm/core/theme/app_theme.dart';
import 'package:earythm/features/onboarding/presentation/onboarding_screen.dart';
import 'package:earythm/shared/widgets/glow_button.dart';
import 'package:earythm/shared/widgets/pill_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Design system', () {
    testWidgets('theme builds with EARYTHM colors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const Scaffold()),
      );
      final theme = Theme.of(tester.element(find.byType(Scaffold)));
      expect(theme.scaffoldBackgroundColor, isNotNull);
      expect(theme.colorScheme.secondary, isNotNull);
    });

    testWidgets('PillChip toggles selection visually', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: PillChip(
              label: 'Songs',
              selected: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      expect(find.text('Songs'), findsOneWidget);
      await tester.tap(find.text('Songs'));
      expect(tapped, isTrue);
    });

    testWidgets('GlowButton with null onPressed does nothing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(
            body: GlowButton(label: 'Start tuning'),
          ),
        ),
      );
      await tester.tap(find.text('Start tuning'));
      await tester.pump();
      expect(find.text('Start tuning'), findsOneWidget);
    });
  });

  testWidgets('Onboarding shows first page and advances', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: const OnboardingScreen()),
    );
    expect(find.textContaining('your signature'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sound profile'), findsOneWidget);
  });
}

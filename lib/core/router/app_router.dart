import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/calibration/presentation/hearing_test_flow.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/studio/presentation/calibration_flow_screen.dart';
import '../../features/studio/presentation/device_manager_screen.dart';
import '../../features/studio/presentation/equalizer_screen.dart';
import '../../features/studio/presentation/results_screen.dart';
import '../../features/studio/presentation/studio_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const library = '/library';
  static const studio = '/studio';
  static const settings = '/settings';

  // Studio sub-routes (pushed, outside the shell).
  static const calibrate = '/studio/calibrate';
  static const devices = '/studio/devices';
  static const effects = '/studio/effects';
  static const results = '/studio/results';
  static const soundId = '/studio/sound-id';
}

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.calibrate,
        builder: (context, state) => const CalibrationFlowScreen(),
      ),
      GoRoute(
        path: AppRoutes.devices,
        builder: (context, state) => const DeviceManagerScreen(),
      ),
      GoRoute(
        path: AppRoutes.effects,
        builder: (context, state) => const EqualizerScreen(),
      ),
      GoRoute(
        path: AppRoutes.soundId,
        builder: (context, state) => const HearingTestFlow(),
      ),
      GoRoute(
        path: AppRoutes.results,
        builder: (context, state) => ResultsScreen(
          deviceKey: state.uri.queryParameters['deviceKey'] ?? '',
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.library,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: LibraryScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.studio,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: StudioScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
    ],
  );
}

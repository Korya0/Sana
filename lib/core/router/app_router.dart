import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/features/azkar_tasbeeh_router.dart';
import 'package:sana/core/router/features/maktaba_router.dart';
import 'package:sana/core/router/features/quran_router.dart';
import 'package:sana/core/router/views/home_view.dart';
import 'package:sana/core/router/views/settings_view.dart';
import 'package:sana/core/widgets/navigation/main_view.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';
import 'package:sana/features/salawat_repeat/presentation/views/salawat_repeat_view.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.homeView,
    observers: [sl<AppRouteObserver>()],

    // Not found
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: AppStateView.error(
          message: AppStrings.pageNotFound,
          onRetry: () => context.go(AppRoutes.homeView),
        ),
      ),
    ),
    routes: [
      // Azkar tasbeeh feature
      ...azkarTasbeehRoutes,

      // Quran reader
      ...quranRoutes,

      // Maktaba books screen and reader
      ...maktabaRoutes,

      // Qibla routes
      GoRoute(
        path: AppRoutes.qiblaView,
        name: AppRoutes.qiblaView,
        builder: (context, state) => const QiblaView(),
      ),

      // Salawat repeat
      GoRoute(
        path: AppRoutes.salawatRepeatView,
        name: AppRoutes.salawatRepeatView,
        builder: (context, state) => const SalawatRepeatView(),
      ),

      // Main shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainView(
          navigationShell: navigationShell,
        ),
        branches: [
          // Home tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeView,
                name: AppRoutes.homeView,
                builder: (context, state) => const HomeView(
                  readingSection: QuranReadingSection(),
                ),
              ),
            ],
          ),

          // Azkar tasbeeh tab
          StatefulShellBranch(routes: [azkarTasbeehTabRoute]),

          // Settings tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settingsView,
                name: AppRoutes.settingsView,
                builder: (context, state) => const SettingsView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

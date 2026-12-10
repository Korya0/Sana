import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/azkar/router/azkar_tasbeeh_router.dart';
import 'package:sana/features/quran/router/quran_router.dart';
import 'package:sana/core/widgets/layout/app_screen_bottom_inset.dart';
import 'package:sana/core/widgets/navigation/main_view.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/core/router/views/home_view.dart';
import 'package:sana/core/router/views/settings_view.dart';
import 'package:sana/features/salawat_repeat/presentation/views/salawat_repeat_view.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

abstract final class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.homeView,
    observers: [AppRouteObserver.instance],

    // Not found
    errorBuilder: (context, state) => Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverSafeArea(
            bottom: false,
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) => SliverFillRemaining(
                hasScrollBody: false,
                child: AppStateView.error(
                  message: AppStrings.pageNotFound,
                  onRetry: () => context.go(AppRoutes.homeView),
                  // The sliver's real extent keeps a fitting state from scrolling.
                  fillHeight: constraints.remainingPaintExtent,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppScreenBottomInset(),
    ),
    routes: [
      // Azkar tasbeeh feature
      ...azkarTasbeehRoutes,

      // Quran reader
      ...quranRoutes,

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

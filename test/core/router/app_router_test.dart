import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/views/home_view.dart';
import 'package:sana/core/router/views/settings_view.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/navigation/main_view.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/presentation/views/azkar_tasbeeh_home_view.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/salawat_repeat/presentation/views/salawat_repeat_view.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('sana_router_test_');

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tempDir.path,
    );
    // Location permission reads as denied, so no geolocator call follows.
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (call) async => switch (call.method) {
        'checkPermissionStatus' => 0,
        'requestPermissions' => <int, int>{},
        _ => null,
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async => call.method == 'initialize' ? true : null,
    );

    if (!sl.isRegistered<AppRouteObserver>()) {
      await setupCoreDependencies(sl);
    }
  });

  tearDownAll(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      null,
    );
    await sl.reset();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows may still hold the box file briefly; harmless leftover.
    }
  });

  group('AppRouter', () {
    test('the removed reminders screen is not reachable', () {
      final paths = _paths(AppRouter.router.configuration.routes);

      expect(paths.where((path) => path.contains('reminder')), isEmpty);
    });

    test('qibla is a route and splash is gone', () {
      final paths = _paths(AppRouter.router.configuration.routes).toList();

      expect(paths, contains(AppRoutes.qiblaView));
      expect(paths, isNot(contains('/splash')));
    });

    test('bottom nav tabs match the shell branches in order', () {
      final shell = AppRouter.router.configuration.routes
          .whereType<StatefulShellRoute>()
          .single;
      final branchPaths = [
        for (final branch in shell.branches)
          (branch.routes.single as GoRoute).path,
      ];

      expect(branchPaths, [
        AppRoutes.homeView,
        AppRoutes.azkarTasbeehHomeView,
        AppRoutes.settingsView,
      ]);
      expect(mainBottomNavTabs, hasLength(branchPaths.length));
      expect(
        mainBottomNavTabs.map((tab) => tab.label).toList(),
        [AppStrings.homeTab, AppStrings.azkarTitle, AppStrings.settingsTab],
      );
    });

    testWidgets('an unknown path reaches the not-found state', (tester) async {
      AppRouter.router.go('/definitely-unknown');

      await tester.pumpWidget(
        localeAppRouter(
          theme: AppTheme.light,
          routerConfig: AppRouter.router,
          builder: (context, child) {
            AppSize.init(context);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppStateView), findsOneWidget);
      expect(find.text(AppStrings.pageNotFound), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('every declared parameterless path builds its view', (
      tester,
    ) async {
      await _pumpRouter(tester);

      const cases = <(String, Type)>[
        (AppRoutes.azkarTasbeehHomeView, AzkarTasbeehHomeView),
        (AppRoutes.settingsView, SettingsView),
        (AppRoutes.qiblaView, QiblaView),
        (AppRoutes.salawatRepeatView, SalawatRepeatView),
        (AppRoutes.homeView, HomeView),
      ];
      for (final (path, viewType) in cases) {
        AppRouter.router.go(path);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(viewType), findsOneWidget, reason: path);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('MainView bottom tabs switch shell branches', (tester) async {
      await _pumpRouter(tester);

      AppRouter.router.go(AppRoutes.homeView);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(MainView), findsOneWidget);

      await tester.tap(find.text(AppStrings.settingsTab));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(SettingsView), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

// Mirrors SanaApp's shell: the ThemeCubit provider sits above the router
// (SettingsView reads it), everything else comes from the real route table.
Future<void> _pumpRouter(WidgetTester tester) => tester.pumpWidget(
  BlocProvider<ThemeCubit>.value(
    value: sl<ThemeCubit>(),
    child: localeAppRouter(
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
    ),
  ),
);

Iterable<String> _paths(List<RouteBase> routes) sync* {
  for (final route in routes) {
    if (route is GoRoute) {
      yield route.path;
      yield* _paths(route.routes);
    } else if (route is StatefulShellRoute) {
      for (final branch in route.branches) {
        yield* _paths(branch.routes);
      }
    }
  }
}

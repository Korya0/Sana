import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/navigation/main_view.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';

void main() {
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
      MaterialApp.router(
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
}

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

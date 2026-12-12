import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationNavigation navigation;

  group('NotificationNavigation', () {
    setUp(() {
      navigation = NotificationNavigation();
    });

    testWidgets('handle dispatches to the registered owner', (tester) async {
      await tester.pumpWidget(
        localeApp(home: const Scaffold(body: SizedBox())),
      );
      final targets = <String>[];
      navigation.register(
        'azkar',
        (target, _) => targets.add(target),
      );

      navigation.handle('azkar:morning');
      await tester.pump();

      expect(targets, ['morning']);
      expect(navigation.pendingPayload, isNull);
    });

    testWidgets('a warm dispatch is not re-dispatched by consumePending', (
      tester,
    ) async {
      await tester.pumpWidget(
        localeApp(home: const Scaffold(body: SizedBox())),
      );
      final targets = <String>[];
      navigation.register(
        'azkar',
        (target, _) => targets.add(target),
      );

      navigation.handle('azkar:morning');
      await tester.pump();
      navigation.consumePending();
      await tester.pump();

      expect(targets, ['morning']);
    });

    testWidgets('any feature can register a handler', (tester) async {
      await tester.pumpWidget(
        localeApp(home: const Scaffold(body: SizedBox())),
      );
      final targets = <String>[];
      navigation.register(
        'quran',
        (target, _) => targets.add(target),
      );

      navigation.handle('quran:review');
      await tester.pump();

      expect(targets, ['review']);
    });

    test('handle can only store the payload for a cold start', () {
      final targets = <String>[];
      navigation.register(
        'azkar',
        (target, _) => targets.add(target),
      );

      navigation.handle('azkar:sleep', navigate: false);

      expect(targets, isEmpty);
      expect(navigation.pendingPayload, 'azkar:sleep');
    });

    test('handle ignores payloads without an owner', () {
      navigation.handle('morning');

      expect(navigation.pendingPayload, isNull);
    });

    testWidgets('consumePending dispatches the stored payload once', (
      tester,
    ) async {
      await tester.pumpWidget(
        localeApp(home: const Scaffold(body: SizedBox())),
      );
      final targets = <String>[];
      navigation.register(
        'azkar',
        (target, _) => targets.add(target),
      );

      navigation.handle('azkar:sleep', navigate: false);
      navigation.consumePending();
      await tester.pump();
      navigation.consumePending();
      await tester.pump();

      expect(targets, ['sleep']);
      expect(navigation.pendingPayload, isNull);
    });

    testWidgets('a registered handler keeps a route to go back to', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: AppRoutes.homeView,
            builder: (context, state) => const Scaffold(body: Text('home')),
          ),
          GoRoute(
            path: AppRoutes.azkarTasbeehHomeView,
            builder: (context, state) => const Scaffold(body: Text('azkar')),
          ),
          GoRoute(
            path: AppRoutes.zikrListView,
            name: AppRoutes.zikrListView,
            builder: (context, state) =>
                Scaffold(body: Text(state.pathParameters['categoryKey'] ?? '')),
          ),
        ],
      );

      navigation.register('azkar', (target, activeRouter) {
        final navigation = activeRouter ?? router;
        navigation.go(AppRoutes.azkarTasbeehHomeView);
        navigation.pushNamed(
          AppRoutes.zikrListView,
          pathParameters: {AppRoutes.categoryParam: target},
        );
      });

      await tester.pumpWidget(localeAppRouter(routerConfig: router));
      navigation.handle('azkar:morning', router: router);
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, '/azkar/morning');
      expect(router.canPop(), isTrue);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    NotificationNavigation.pendingPayload = null;
    NotificationNavigation.clearHandlers();
  });

  testWidgets('handle dispatches to the registered owner', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final targets = <String>[];
    NotificationNavigation.register(
      'azkar',
      (target, _) => targets.add(target),
    );

    NotificationNavigation.handle('azkar:morning');
    await tester.pump();

    expect(targets, ['morning']);
    expect(NotificationNavigation.pendingPayload, isNull);
  });

  testWidgets('a warm dispatch is not re-dispatched by consumePending', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final targets = <String>[];
    NotificationNavigation.register(
      'azkar',
      (target, _) => targets.add(target),
    );

    NotificationNavigation.handle('azkar:morning');
    await tester.pump();
    NotificationNavigation.consumePending();
    await tester.pump();

    expect(targets, ['morning']);
  });

  testWidgets('any feature can register a handler', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final targets = <String>[];
    NotificationNavigation.register(
      'quran',
      (target, _) => targets.add(target),
    );

    NotificationNavigation.handle('quran:review');
    await tester.pump();

    expect(targets, ['review']);
  });

  test('handle can only store the payload for a cold start', () {
    final targets = <String>[];
    NotificationNavigation.register(
      'azkar',
      (target, _) => targets.add(target),
    );

    NotificationNavigation.handle('azkar:sleep', navigate: false);

    expect(targets, isEmpty);
    expect(NotificationNavigation.pendingPayload, 'azkar:sleep');
  });

  test('handle ignores payloads without an owner', () {
    NotificationNavigation.handle('morning');

    expect(NotificationNavigation.pendingPayload, isNull);
  });

  testWidgets('consumePending dispatches the stored payload once', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final targets = <String>[];
    NotificationNavigation.register(
      'azkar',
      (target, _) => targets.add(target),
    );

    NotificationNavigation.handle('azkar:sleep', navigate: false);
    NotificationNavigation.consumePending();
    await tester.pump();
    NotificationNavigation.consumePending();
    await tester.pump();

    expect(targets, ['sleep']);
    expect(NotificationNavigation.pendingPayload, isNull);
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

    NotificationNavigation.register('azkar', (target, activeRouter) {
      final navigation = activeRouter ?? router;
      navigation.go(AppRoutes.azkarTasbeehHomeView);
      navigation.pushNamed(
        AppRoutes.zikrListView,
        pathParameters: {AppRoutes.categoryParam: target},
      );
    });

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    NotificationNavigation.handle('azkar:morning', router: router);
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, '/azkar/morning');
    expect(router.canPop(), isTrue);
  });
}

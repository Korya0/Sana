import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_notification_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    NotificationNavigation.pendingPayload = null;
    NotificationNavigation.clearHandlers();
  });

  tearDown(NotificationNavigation.clearHandlers);

  testWidgets('opens the repeat screen over home so back returns home', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.settingsView,
      routes: [
        GoRoute(
          path: AppRoutes.homeView,
          builder: (context, state) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: AppRoutes.settingsView,
          builder: (context, state) => const Scaffold(body: Text('settings')),
        ),
        GoRoute(
          path: AppRoutes.salawatRepeatView,
          name: AppRoutes.salawatRepeatView,
          builder: (context, state) => const Scaffold(body: Text('repeat')),
        ),
      ],
    );

    SalawatRepeatNotificationNavigation.register();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    NotificationNavigation.handle(
      SalawatRepeatConstants.notificationPayload,
      router: router,
    );
    await tester.pumpAndSettle();

    expect(find.text('repeat'), findsOneWidget);
    expect(router.state.matchedLocation, AppRoutes.salawatRepeatView);
    expect(router.canPop(), isTrue);

    router.pop();
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(router.state.matchedLocation, AppRoutes.homeView);
    expect(router.canPop(), isFalse);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_notification_navigation.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationNavigation navigation;

  group('SalawatRepeatNotificationNavigation', () {
    setUp(() {
      navigation = NotificationNavigation();
    });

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

      navigation.register(
        SalawatRepeatConstants.owner,
        SalawatRepeatNotificationNavigation.open,
      );
      await tester.pumpWidget(localeAppRouter(routerConfig: router));

      navigation.handle(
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
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/presentation/utils/azkar_notification_navigation.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationNavigation navigation;

  group('AzkarNotificationNavigation', () {
    setUp(() {
      navigation = NotificationNavigation();
    });

    testWidgets('registers the azkar owner and opens the category reader', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: AppRoutes.homeView,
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
            builder: (context, state) => Scaffold(
              body: Text(state.pathParameters[AppRoutes.categoryParam] ?? ''),
            ),
          ),
        ],
      );

      navigation.register(
        AzkarReminderConstants.owner,
        AzkarNotificationNavigation.openCategory,
      );
      await tester.pumpWidget(localeAppRouter(routerConfig: router));

      navigation.handle(
        '${AzkarReminderConstants.owner}:morning',
        router: router,
      );
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, '/azkar/morning');
      expect(router.canPop(), isTrue);
    });
  });
}

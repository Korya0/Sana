import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';

abstract final class AzkarNotificationNavigation {
  // Registers the azkar notification tap handler
  static void register() {
    NotificationNavigation.register(
      AzkarReminderConstants.owner,
      _openCategory,
    );
  }

  // Opens the azkar reader with the shell underneath
  static void _openCategory(String categoryId, GoRouter? router) {
    final navigation = router ?? AppRouter.router;
    navigation.go(AppRoutes.azkarTasbeehHomeView);
    navigation.pushNamed(
      AppRoutes.zikrListView,
      pathParameters: {AppRoutes.categoryParam: categoryId},
    );
  }
}

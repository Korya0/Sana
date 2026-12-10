import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';

abstract final class DhikrRepeatNotificationNavigation {
  // Registers the dhikr notification tap handler
  static void register() {
    NotificationNavigation.register(DhikrRepeatConstants.owner, _open);
  }

  // Opens the dhikr screen pushed over the current stack
  static void _open(String target, GoRouter? router) {
    final navigation = router ?? AppRouter.router;
    navigation.pushNamed(AppRoutes.dhikrRepeatView);
  }
}

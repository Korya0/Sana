import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';

abstract final class SalawatRepeatNotificationNavigation {
  // Registers the salawat notification tap handler
  static void register() {
    NotificationNavigation.register(SalawatRepeatConstants.owner, _open);
  }

  // Opens the salawat screen over home, so back returns home
  static void _open(String target, GoRouter? router) {
    final navigation = router ?? AppRouter.router;
    navigation.go(AppRoutes.homeView);
    navigation.pushNamed(AppRoutes.salawatRepeatView);
  }
}

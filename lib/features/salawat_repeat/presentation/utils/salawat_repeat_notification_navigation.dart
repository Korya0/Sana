import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';

abstract final class SalawatRepeatNotificationNavigation {
  // Opens the salawat screen over home, so back returns home
  static void open(String target, GoRouter? router) {
    final navigation = router ?? AppRouter.router;
    navigation.go(AppRoutes.homeView);
    navigation.pushNamed(AppRoutes.salawatRepeatView);
  }
}

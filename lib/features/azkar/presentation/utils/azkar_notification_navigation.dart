import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_router.dart';
import 'package:sana/core/router/app_routes.dart';

abstract final class AzkarNotificationNavigation {
  // Opens the azkar reader with the shell underneath
  static void openCategory(String categoryId, GoRouter? router) {
    final navigation = router ?? AppRouter.router;
    navigation.go(AppRoutes.azkarTasbeehHomeView);
    navigation.pushNamed(
      AppRoutes.zikrListView,
      pathParameters: {AppRoutes.categoryParam: categoryId},
    );
  }
}

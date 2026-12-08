import 'package:flutter/widgets.dart';
import 'package:sana/core/utils/app_logger.dart';

final class AppRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  AppRouteObserver._();

  static final AppRouteObserver instance = AppRouteObserver._();
  static const AppLogger _logger = AppLogger();

  String _nameOf(Route<dynamic>? route) {
    if (route == null) return 'none';
    final name = route.settings.name;
    if (name != null && name.isNotEmpty) return name;
    return route.runtimeType.toString();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logger.nav('-> ${_nameOf(route)}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logger.nav('<- ${_nameOf(route)} (to ${_nameOf(previousRoute)})');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _logger.nav('replace ${_nameOf(oldRoute)} -> ${_nameOf(newRoute)}');
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _logger.nav('remove ${_nameOf(route)}');
  }
}

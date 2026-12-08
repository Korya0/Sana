import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';

typedef NotificationTargetHandler =
    void Function(String target, GoRouter? router);

abstract final class NotificationNavigation {
  NotificationNavigation._();

  static String? pendingPayload;

  static final Map<String, NotificationTargetHandler> _handlers =
      <String, NotificationTargetHandler>{};

  // Register a handler for a feature owner
  static void register(String owner, NotificationTargetHandler handler) =>
      _handlers[owner] = handler;

  // Clears handlers — used in tests
  static void clearHandlers() => _handlers.clear();

  // Handles a notification tap
  static void handle(
    String? payload, {
    GoRouter? router,
    bool navigate = true,
  }) {
    final parsed = _parse(payload);
    if (parsed == null) return;

    if (!navigate) {
      pendingPayload = payload;
      return;
    }
    _dispatch(parsed.$1, parsed.$2, router);
  }

  // Consumes a tap that happened while the app was not running
  static void consumePending({GoRouter? router}) {
    final payload = pendingPayload;
    if (payload == null) return;

    pendingPayload = null;
    final parsed = _parse(payload);
    if (parsed == null) return;

    _dispatch(parsed.$1, parsed.$2, router);
  }

  // Parses owner:target
  static (String, String)? _parse(String? payload) {
    if (payload == null) return null;

    final index = payload.indexOf(NotificationConstants.payloadSeparator);
    if (index <= 0) return null;

    final owner = payload.substring(0, index);
    final target = payload.substring(index + 1);
    if (target.isEmpty) return null;

    return (owner, target);
  }

  // Dispatches to the feature handler after the first frame
  static void _dispatch(String owner, String target, GoRouter? router) {
    final handler = _handlers[owner];
    if (handler == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      handler(target, router);
    });
  }
}

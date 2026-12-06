import 'package:sana/core/services/notifications/app_notification.dart';

abstract final class NotificationBudget {
  NotificationBudget._();

  static const int totalLimit = 30;

  static bool canAdd({
    required List<AppNotification> existing,
    required String owner,
    required int ownerLimit,
  }) {
    if (existing.length >= totalLimit) return false;
    return existing.where((item) => item.owner == owner).length < ownerLimit;
  }
}

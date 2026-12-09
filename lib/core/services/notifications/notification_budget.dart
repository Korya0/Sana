import 'package:sana/core/services/notifications/app_notification.dart';

abstract final class NotificationBudget {
  NotificationBudget._();

  static const int totalLimit = 30;

  /// Slots kept free for the adhan, which the app schedules last.
  static const int adhanReserve = 5;

  /// Slots any reminder may use, so the adhan always finds room.
  static const int schedulableLimit = totalLimit - adhanReserve;

  static bool canAdd({
    required List<AppNotification> existing,
    required String owner,
    required int ownerLimit,
  }) {
    if (existing.length >= schedulableLimit) return false;
    return existing.where((item) => item.owner == owner).length < ownerLimit;
  }
}

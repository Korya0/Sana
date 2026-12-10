import 'package:sana/core/services/notifications/app_notification.dart';

abstract final class NotificationBudget {
  static const int totalLimit = 30;

  /// Slots kept free for the adhan, which the app schedules last.
  static const int adhanReserve = 5;

  /// Slots any reminder may use, so the adhan always finds room.
  static const int schedulableLimit = totalLimit - adhanReserve;

  /// Whether [existing] still fits under the schedulable cap.
  static bool canAdd({required List<AppNotification> existing}) =>
      existing.length < schedulableLimit;
}

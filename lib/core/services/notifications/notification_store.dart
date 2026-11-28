import 'package:sana/core/services/notifications/app_notification.dart';

abstract interface class NotificationStore {
  // Load
  List<AppNotification> load();

  // Save
  Future<void> save(List<AppNotification> notifications);
}

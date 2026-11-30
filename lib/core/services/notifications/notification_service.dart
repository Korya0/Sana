import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';

class NotificationService {
  NotificationService({
    required this.platform,
    required this.store,
    required this.logger,
  });

  final NotificationPlatform platform;
  final NotificationStore store;
  final AppLogger logger;

  // Initialize
  Future<void> initialize() => platform.initialize();

  // Notification permission status
  Future<bool> hasNotificationPermission() =>
      platform.hasNotificationPermission();

  // Notification permission
  Future<Result<bool>> requestNotificationPermission() async {
    try {
      return Result.success(await platform.requestNotificationPermission());
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: requestNotificationPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        UnknownFailure(message: AppStrings.notificationPermissionError),
      );
    }
  }

  // Exact alarm permission
  Future<bool> canScheduleExact() => platform.canScheduleExactNotifications();

  // Requests exact alarm permission
  Future<void> requestExactAlarms() => platform.requestExactAlarmsPermission();

  // Notification settings
  Future<void> openNotificationSettings() =>
      platform.openNotificationSettings();

  // Schedule
  Future<Result<void>> schedule(
    AppNotification notification, {
    required DateTime now,
  }) async {
    try {
      if (store.load().any((item) => item.id == notification.id)) {
        await cancel(notification.id);
      }
      await _register(notification, now: now);
      return const Success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: schedule failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.notificationScheduleError),
      );
    }
  }

  // Cancel
  Future<void> cancel(String id) async {
    await platform.cancel(id);
    final remaining = store.load().where((item) => item.id != id).toList();
    await store.save(remaining);
  }

  // Cancel by owner
  Future<void> cancelByOwner(String owner) async {
    final items = store.load();
    final removed = items.where((item) => item.owner == owner).toList();
    for (final item in removed) {
      await platform.cancel(item.id);
    }
    await store.save(
      items.where((item) => item.owner != owner).toList(),
    );
  }

  // Reschedule all
  Future<void> rescheduleAll({required DateTime now}) async {
    for (final item in store.load()) {
      await _register(item, now: now);
    }
  }

  // Permission state changed
  Future<bool> refreshAfterPermissionChange({required DateTime now}) async {
    await rescheduleAll(now: now);
    return canScheduleExact();
  }

  // Register
  Future<void> _register(AppNotification item, {required DateTime now}) async {
    final exact = await platform.canScheduleExactNotifications();
    final scheduled = _nextOccurrence(item, now);
    await platform.zonedSchedule(item, scheduled, exact);

    final items = store.load().where((other) => other.id != item.id).toList();
    await store.save([...items, item]);
  }

  // Next occurrence
  DateTime _nextOccurrence(AppNotification item, DateTime now) {
    for (var offset = 0; offset <= 7; offset++) {
      final candidate = DateTime(
        now.year,
        now.month,
        now.day + offset,
        item.hour,
        item.minute,
      );
      if (candidate.isAfter(now) && item.weekdays.contains(candidate.weekday)) {
        return candidate;
      }
    }
    return DateTime(now.year, now.month, now.day + 1, item.hour, item.minute);
  }
}

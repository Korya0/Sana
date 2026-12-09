import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_budget.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/services/notifications/permission_handler_battery_optimization_platform.dart';
import 'package:sana/core/utils/app_logger.dart';

class NotificationService {
  NotificationService({
    required this.platform,
    required this.store,
    required this.logger,
    BatteryOptimizationPlatform? batteryOptimization,
  }) : batteryOptimization =
           batteryOptimization ??
           const PermissionHandlerBatteryOptimizationPlatform();

  final NotificationPlatform platform;
  final NotificationStore store;
  final AppLogger logger;
  final BatteryOptimizationPlatform batteryOptimization;

  // Initialize
  Future<void> initialize() async {
    try {
      await platform.initialize();
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: initialize failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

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
  Future<void> openNotificationSettings() async {
    try {
      await platform.openNotificationSettings();
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: openNotificationSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // Battery optimization exemption status
  Future<Result<bool>> isIgnoringBatteryOptimizations() async {
    try {
      return Result.success(
        await batteryOptimization.isIgnoringBatteryOptimizations(),
      );
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: isIgnoringBatteryOptimizations failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        UnknownFailure(
          message: AppStrings.notificationBatteryOptimizationError,
        ),
      );
    }
  }

  // Requests the battery optimization exemption
  Future<Result<void>> requestIgnoreBatteryOptimizations() async {
    try {
      final granted = await batteryOptimization
          .requestIgnoreBatteryOptimizations();
      if (!granted) {
        return const Result.failure(
          UnknownFailure(
            message: AppStrings.notificationBatteryOptimizationDenied,
          ),
        );
      }
      return const Success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: requestIgnoreBatteryOptimizations failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        UnknownFailure(
          message: AppStrings.notificationBatteryOptimizationError,
        ),
      );
    }
  }

  // Reminders already stored, for a feature that keeps its own schedule but
  // shares the app-wide budget
  List<AppNotification> storedReminders() => store.load();

  // Schedule
  Future<Result<void>> schedule(
    AppNotification notification, {
    required DateTime now,
    int ownerLimit = NotificationBudget.schedulableLimit,
  }) async {
    try {
      final items = store.load();
      final replacesExisting = items.any((item) => item.id == notification.id);
      if (!replacesExisting &&
          !NotificationBudget.canAdd(
            existing: items,
            owner: notification.owner,
            ownerLimit: ownerLimit,
          )) {
        return const FailureResult(
          UnknownFailure(message: AppStrings.notificationLimitReached),
        );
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
    try {
      await platform.cancel(id);
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: cancel failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
    await _removeFromStore((item) => item.id == id);
  }

  // Cancel by owner
  Future<void> cancelByOwner(String owner) async {
    final List<AppNotification> items;
    try {
      items = store.load();
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: cancelByOwner failed',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }

    for (final item in items.where((item) => item.owner == owner)) {
      try {
        await platform.cancel(item.id);
      } on Object catch (error, stackTrace) {
        logger.error(
          'NotificationService: cancelByOwner failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    // Reconcile even when a platform cancel failed midway.
    try {
      await store.save(items.where((item) => item.owner != owner).toList());
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: cancelByOwner failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // Reschedule all
  Future<void> rescheduleAll({required DateTime now}) async {
    final List<AppNotification> items;
    try {
      items = store.load();
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: reschedule failed',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }

    for (final item in items) {
      try {
        await _register(item, now: now);
      } on Object catch (error, stackTrace) {
        logger.error(
          'NotificationService: reschedule failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  // Permission state changed
  Future<bool> refreshAfterPermissionChange({required DateTime now}) async {
    try {
      await rescheduleAll(now: now);
      return await canScheduleExact();
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: refreshAfterPermissionChange failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  // Register
  Future<void> _register(AppNotification item, {required DateTime now}) async {
    final exact = await platform.canScheduleExactNotifications();
    final scheduled = _nextOccurrence(item, now);
    await platform.zonedSchedule(item, scheduled, exact);

    final items = store.load().where((other) => other.id != item.id).toList();
    await store.save([...items, item]);
  }

  // Removes matching reminders from the store, logging instead of throwing
  Future<void> _removeFromStore(bool Function(AppNotification) matches) async {
    try {
      final remaining = store.load().where((item) => !matches(item)).toList();
      await store.save(remaining);
    } on Object catch (error, stackTrace) {
      logger.error(
        'NotificationService: cancel failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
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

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
    required NotificationPlatform platform,
    required NotificationStore store,
    required AppLogger logger,
    BatteryOptimizationPlatform? batteryOptimization,
  }) : _platform = platform,
       _store = store,
       _logger = logger,
       _batteryOptimization =
           batteryOptimization ??
           const PermissionHandlerBatteryOptimizationPlatform();

  final NotificationPlatform _platform;
  final NotificationStore _store;
  final AppLogger _logger;
  final BatteryOptimizationPlatform _batteryOptimization;

  // Initialize
  Future<void> initialize() async {
    try {
      await _platform.initialize();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: initialize failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
  }

  // Notification permission status
  Future<bool> hasNotificationPermission() async {
    try {
      return await _platform.hasNotificationPermission();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: hasNotificationPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return false;
    }
  }

  // Notification permission
  Future<Result<bool>> requestNotificationPermission() async {
    try {
      return Result.success(await _platform.requestNotificationPermission());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: requestNotificationPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.notificationPermissionError),
      );
    }
  }

  // Exact alarm permission
  Future<bool> canScheduleExact() async {
    try {
      return await _platform.canScheduleExactNotifications();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: canScheduleExact failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return false;
    }
  }

  // Requests exact alarm permission
  Future<void> requestExactAlarms() async {
    try {
      await _platform.requestExactAlarmsPermission();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: requestExactAlarms failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
  }

  // Notification settings
  Future<void> openNotificationSettings() async {
    try {
      await _platform.openNotificationSettings();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: openNotificationSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
  }

  // Battery optimization exemption status
  Future<Result<bool>> isIgnoringBatteryOptimizations() async {
    try {
      return Result.success(
        await _batteryOptimization.isIgnoringBatteryOptimizations(),
      );
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: isIgnoringBatteryOptimizations failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(
          message: AppStrings.notificationBatteryOptimizationError,
        ),
      );
    }
  }

  // Requests the battery optimization exemption
  Future<Result<void>> requestIgnoreBatteryOptimizations() async {
    try {
      final granted = await _batteryOptimization
          .requestIgnoreBatteryOptimizations();
      if (!granted) {
        return const Result.failure(
          PermissionFailure(
            message: AppStrings.notificationBatteryOptimizationDenied,
          ),
        );
      }
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: requestIgnoreBatteryOptimizations failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(
          message: AppStrings.notificationBatteryOptimizationError,
        ),
      );
    }
  }

  // Schedule
  Future<Result<void>> schedule(
    AppNotification notification, {
    required DateTime now,
  }) async {
    try {
      final items = _store.load();
      final replacesExisting = items.any((item) => item.id == notification.id);
      if (!replacesExisting && !NotificationBudget.canAdd(existing: items)) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.notificationLimitReached),
        );
      }
      await _register(notification, now: now);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: schedule failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        GeneralFailure(message: AppStrings.notificationScheduleError),
      );
    }
  }

  // Cancel
  Future<void> cancel(String id) async {
    try {
      await _platform.cancel(id);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: cancel failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
    // Reconcile the store even when the platform cancel failed.
    await _removeFromStore((item) => item.id == id);
  }

  // Reschedule all
  Future<void> rescheduleAll({required DateTime now}) async {
    final List<AppNotification> items;
    try {
      items = _store.load();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: reschedule failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return;
    }

    for (final item in items) {
      try {
        await _register(item, now: now);
      } on Object catch (error, stackTrace) {
        _logger.error(
          'NotificationService: reschedule failed',
          error: error,
          stackTrace: stackTrace,
          report: false,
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
      _logger.error(
        'NotificationService: refreshAfterPermissionChange failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return false;
    }
  }

  // Register
  Future<void> _register(AppNotification item, {required DateTime now}) async {
    final exact = await _platform.canScheduleExactNotifications();
    final scheduled = _nextOccurrence(item, now);
    await _platform.zonedSchedule(item, scheduled, exact);

    try {
      final items = _store
          .load()
          .where((other) => other.id != item.id)
          .toList();
      await _store.save([...items, item]);
    } on Object catch (error, stackTrace) {
      // Roll back the platform schedule so both sides stay in sync.
      try {
        await _platform.cancel(item.id);
      } on Object catch (cancelError, cancelStackTrace) {
        _logger.error(
          'NotificationService: schedule failed',
          error: cancelError,
          stackTrace: cancelStackTrace,
          report: false,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  // Removes matching reminders from the store, logging instead of throwing
  Future<void> _removeFromStore(bool Function(AppNotification) matches) async {
    try {
      final remaining = _store.load().where((item) => !matches(item)).toList();
      await _store.save(remaining);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'NotificationService: cancel failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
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

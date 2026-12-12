import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_budget.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';

class NotificationService {
  NotificationService({
    required NotificationPlatform platform,
    required NotificationStore store,
    required AppLogger logger,
    required BatteryOptimizationPlatform batteryOptimization,
  }) : _platform = platform,
       _store = store,
       _logger = logger,
       _batteryOptimization = batteryOptimization;

  final NotificationPlatform _platform;
  final NotificationStore _store;
  final AppLogger _logger;
  final BatteryOptimizationPlatform _batteryOptimization;

  // Initialize
  Future<void> initialize() => _guard(
    () => _platform.initialize(),
    'NotificationService: initialize failed',
  );

  // Notification permission status
  Future<bool> hasNotificationPermission() async =>
      await _guard(
        () => _platform.hasNotificationPermission(),
        'NotificationService: hasNotificationPermission failed',
      ) ??
      false;

  // Notification permission
  Future<Result<bool>> requestNotificationPermission() async {
    final granted = await _guard(
      () => _platform.requestNotificationPermission(),
      'NotificationService: requestNotificationPermission failed',
    );
    return granted == null
        ? const Result.failure(
            PermissionFailure(message: AppStrings.notificationPermissionError),
          )
        : Result.success(granted);
  }

  // Exact alarm permission
  Future<bool> canScheduleExact() async =>
      await _guard(
        () => _platform.canScheduleExactNotifications(),
        'NotificationService: canScheduleExact failed',
      ) ??
      false;

  // Requests exact alarm permission
  Future<void> requestExactAlarms() => _guard(
    () => _platform.requestExactAlarmsPermission(),
    'NotificationService: requestExactAlarms failed',
  );

  // Notification settings
  Future<void> openNotificationSettings() => _guard(
    () => _platform.openNotificationSettings(),
    'NotificationService: openNotificationSettings failed',
  );

  // Battery optimization exemption status
  Future<Result<bool>> isIgnoringBatteryOptimizations() async {
    final ignoring = await _guard(
      () => _batteryOptimization.isIgnoringBatteryOptimizations(),
      'NotificationService: isIgnoringBatteryOptimizations failed',
    );
    return ignoring == null
        ? const Result.failure(
            PermissionFailure(
              message: AppStrings.notificationBatteryOptimizationError,
            ),
          )
        : Result.success(ignoring);
  }

  // Requests the battery optimization exemption
  Future<Result<void>> requestIgnoreBatteryOptimizations() async {
    final granted = await _guard(
      () => _batteryOptimization.requestIgnoreBatteryOptimizations(),
      'NotificationService: requestIgnoreBatteryOptimizations failed',
    );
    if (granted == null) {
      return const Result.failure(
        PermissionFailure(
          message: AppStrings.notificationBatteryOptimizationError,
        ),
      );
    }
    return granted
        ? const Result.success(null)
        : const Result.failure(
            PermissionFailure(
              message: AppStrings.notificationBatteryOptimizationDenied,
            ),
          );
  }

  // Schedule
  Future<Result<void>> schedule(
    AppNotification notification, {
    required DateTime now,
  }) async {
    final result = await _guard(() async {
      if (!_isValid(notification)) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.notificationScheduleError),
        );
      }
      final items = _store.load();
      final replacesExisting = items.any(
        (item) => item.id == notification.id,
      );
      if (!replacesExisting && !NotificationBudget.canAdd(existing: items)) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.notificationLimitReached),
        );
      }
      return _register(notification, now: now);
    }, 'NotificationService: schedule failed');
    return result ??
        const Result.failure(
          GeneralFailure(message: AppStrings.notificationScheduleError),
        );
  }

  // Cancel
  Future<void> cancel(String id) async {
    await _guard(
      () => _platform.cancel(id),
      'NotificationService: cancel failed',
    );
    // Reconcile the store even when the platform cancel failed.
    await _removeFromStore((item) => item.id == id);
  }

  // Reschedule all
  Future<void> rescheduleAll({required DateTime now}) async {
    final items = await _guard(
      () async => _store.load(),
      'NotificationService: reschedule failed',
    );
    if (items == null || items.isEmpty) {
      return;
    }

    final exact = await _guard(
      () => _platform.canScheduleExactNotifications(),
      'NotificationService: reschedule failed',
    );
    if (exact == null) {
      return;
    }

    final scheduledIds = <String>[];
    for (final item in items) {
      await _guard(() async {
        await _platform.zonedSchedule(
          item,
          _nextOccurrence(item, now),
          exact,
        );
        scheduledIds.add(item.id);
      }, 'NotificationService: reschedule failed');
    }

    try {
      await _store.save(items);
    } on Object catch (error, stackTrace) {
      // Roll back the platform schedules so both sides stay in sync.
      for (final id in scheduledIds) {
        await _cancelScheduled(id);
      }
      _logger.error(
        'NotificationService: reschedule failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
  }

  // Permission state changed
  Future<bool> refreshAfterPermissionChange({required DateTime now}) async {
    final exact = await _guard(() async {
      await rescheduleAll(now: now);
      return canScheduleExact();
    }, 'NotificationService: refreshAfterPermissionChange failed');
    return exact ?? false;
  }

  // Register
  Future<Result<void>> _register(
    AppNotification item, {
    required DateTime now,
  }) async {
    final exact = await _platform.canScheduleExactNotifications();
    final scheduled = _nextOccurrence(item, now);
    await _platform.zonedSchedule(item, scheduled, exact);

    try {
      final stored = _store.load();
      final replacesExisting = stored.any((other) => other.id == item.id);
      final items = stored.where((other) => other.id != item.id).toList();
      // Re-check the budget against the freshly loaded store: a concurrent
      // schedule may have taken the last slot since the caller's check.
      if (!replacesExisting && !NotificationBudget.canAdd(existing: items)) {
        await _cancelScheduled(item.id);
        return const Result.failure(
          GeneralFailure(message: AppStrings.notificationLimitReached),
        );
      }
      await _store.save([...items, item]);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      // Roll back the platform schedule so both sides stay in sync.
      await _cancelScheduled(item.id);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  // Cancels a platform schedule, logging instead of throwing
  Future<void> _cancelScheduled(String id) => _guard(
    () => _platform.cancel(id),
    'NotificationService: schedule failed',
  );

  // Removes matching reminders from the store, logging instead of throwing
  Future<void> _removeFromStore(
    bool Function(AppNotification) matches,
  ) async {
    await _guard(() async {
      final remaining = _store.load().where((item) => !matches(item)).toList();
      await _store.save(remaining);
    }, 'NotificationService: cancel failed');
  }

  // Whether [item] has a schedulable time and at least one valid weekday
  bool _isValid(AppNotification item) =>
      item.hour >= 0 &&
      item.hour <= 23 &&
      item.minute >= 0 &&
      item.minute <= 59 &&
      item.weekdays.isNotEmpty &&
      item.weekdays.every((day) => day >= 1 && day <= 7);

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
    // Unreachable for a validated notification: offsets 0..7 cover every
    // weekday, so a valid weekday set always matches within the loop.
    throw StateError('NotificationService: no occurrence for ${item.id}');
  }

  // Runs [call], returning null and logging when it fails
  Future<T?> _guard<T>(Future<T> Function() call, String logMessage) async {
    try {
      return await call();
    } on Object catch (error, stackTrace) {
      _logger.error(
        logMessage,
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return null;
    }
  }
}

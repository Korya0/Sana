import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';

import '../../../helpers/recording_logger.dart';

class _FakePlatform implements NotificationPlatform {
  final List<String> scheduled = <String>[];
  final List<DateTime> scheduledDates = <DateTime>[];
  final List<String> cancelled = <String>[];
  final List<bool> exactModes = <bool>[];
  final Set<String> failingCancelIds = <String>{};
  bool exactAvailable = true;
  bool exactCheckError = false;
  bool failPermissionRequest = false;
  bool failPermissionStatus = false;
  bool failExactRequest = false;
  bool failInitialize = false;
  bool failOpenSettings = false;
  String? failingScheduleId;
  int exactQueryCount = 0;

  @override
  Future<void> initialize() async {
    if (failInitialize) throw StateError('initialize failed');
  }

  @override
  Future<bool> hasNotificationPermission() async {
    if (failPermissionStatus) throw StateError('permission status failed');
    return true;
  }

  @override
  Future<bool> requestNotificationPermission() async {
    if (failPermissionRequest) throw StateError('permission failed');
    return true;
  }

  @override
  Future<bool> canScheduleExactNotifications() async {
    exactQueryCount++;
    if (exactCheckError) throw StateError('exact check failed');
    return exactAvailable;
  }

  @override
  Future<void> requestExactAlarmsPermission() async {
    if (failExactRequest) throw StateError('exact request failed');
  }

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {
    if (notification.id == failingScheduleId) {
      throw StateError('schedule failed');
    }
    scheduled.add(notification.id);
    scheduledDates.add(scheduledAt);
    exactModes.add(exact);
  }

  @override
  Future<void> openNotificationSettings() async {
    if (failOpenSettings) throw StateError('open settings failed');
  }

  @override
  Future<void> cancel(String id) async {
    if (failingCancelIds.contains(id)) throw StateError('cancel failed');
    cancelled.add(id);
  }
}

class _FakeBatteryOptimizationPlatform implements BatteryOptimizationPlatform {
  bool ignoring = true;
  bool requestResult = true;
  bool failStatus = false;
  bool failRequest = false;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (failStatus) throw StateError('status failed');
    return ignoring;
  }

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (failRequest) throw StateError('request failed');
    return requestResult;
  }
}

class _FakeStore implements NotificationStore {
  final List<AppNotification> items = <AppNotification>[];
  bool failSave = false;
  int saveCount = 0;

  @override
  List<AppNotification> load() => List.unmodifiable(items);

  @override
  Future<void> save(List<AppNotification> notifications) async {
    saveCount++;
    if (failSave) throw StateError('save failed');
    items
      ..clear()
      ..addAll(notifications);
  }
}

AppNotification reminder(
  String id,
  String owner, {
  int hour = 8,
  int minute = 0,
  Set<int> weekdays = const {1, 2, 3, 4, 5, 6, 7},
}) => AppNotification(
  id: id,
  owner: owner,
  title: 'title',
  body: 'body',
  hour: hour,
  minute: minute,
  weekdays: weekdays,
);

void main() {
  late _FakePlatform platform;
  late _FakeStore store;
  late _FakeBatteryOptimizationPlatform battery;
  late RecordingLogger logger;
  late NotificationService service;
  // Saturday 2026-11-28, 06:00 local time.
  final now = DateTime(2026, 11, 28, 6);

  setUp(() {
    platform = _FakePlatform();
    store = _FakeStore();
    battery = _FakeBatteryOptimizationPlatform();
    logger = RecordingLogger();
    service = NotificationService(
      platform: platform,
      store: store,
      logger: logger,
      batteryOptimization: battery,
    );
  });

  group('schedule', () {
    test('replaces the stored reminder for the same id', () async {
      await service.schedule(reminder('a', 'azkar'), now: now);
      await service.schedule(reminder('a', 'azkar'), now: now);

      expect(platform.cancelled, isEmpty);
      expect(platform.scheduled, ['a', 'a']);
      expect(store.items.length, 1);
    });

    test('uses inexact mode when exact alarms are unavailable', () async {
      platform.exactAvailable = false;

      final result = await service.schedule(reminder('b', 'quran'), now: now);

      expect(result, isA<Success<void>>());
      expect(platform.exactModes, [false]);
    });

    test('arms today when the time is ahead and today is selected', () async {
      await service.schedule(
        reminder('a', 'azkar', weekdays: {6}),
        now: now,
      );

      expect(platform.scheduledDates, [DateTime(2026, 11, 28, 8)]);
    });

    test('skips to the next selected weekday', () async {
      await service.schedule(
        reminder('a', 'azkar', weekdays: {1}),
        now: now,
      );

      // Next Monday after Saturday 2026-11-28.
      expect(platform.scheduledDates, [DateTime(2026, 11, 30, 8)]);
    });

    test('moves a passed time to next week for the same weekday', () async {
      await service.schedule(
        reminder('a', 'azkar', hour: 5, weekdays: {6}),
        now: now,
      );

      expect(platform.scheduledDates, [DateTime(2026, 12, 5, 5)]);
    });

    test('returns a failure and logs when the platform throws', () async {
      platform.failingScheduleId = 'a';

      final result = await service.schedule(reminder('a', 'azkar'), now: now);

      expect(result, isA<FailureResult<void>>());
      expect(logger.messages, ['NotificationService: schedule failed']);
      expect(logger.errors.single, isA<StateError>());
      expect(logger.stackTraces.single, isNotNull);
      expect(platform.scheduled, isEmpty);
      expect(store.items, isEmpty);
    });

    test('keeps the stored reminder when re-registration fails', () async {
      await service.schedule(reminder('a', 'azkar'), now: now);
      platform.scheduled.clear();
      platform.failingScheduleId = 'a';

      final result = await service.schedule(
        reminder('a', 'azkar', hour: 9),
        now: now,
      );

      expect(result, isA<FailureResult<void>>());
      expect(store.items.single.hour, 8);
      expect(platform.scheduled, isEmpty);
    });

    test('rolls back the platform schedule when storing fails', () async {
      store.failSave = true;

      final result = await service.schedule(reminder('a', 'azkar'), now: now);

      expect(result, isA<FailureResult<void>>());
      expect(platform.cancelled, ['a']);
      expect(store.items, isEmpty);
    });

    test(
      'rejects a new reminder when the schedulable cap is reached',
      () async {
        store.items.addAll(
          List.generate(25, (i) => reminder('r$i', 'azkar')),
        );

        final result = await service.schedule(
          reminder('new', 'quran'),
          now: now,
        );

        expect(result, isA<FailureResult<void>>());
        expect(platform.scheduled, isEmpty);
        expect(store.items.length, 25);
        expect(logger.messages, isEmpty);
      },
    );

    test('replaces an existing reminder even at the total cap', () async {
      store.items.addAll(
        List.generate(30, (i) => reminder('r$i', 'azkar')),
      );

      final result = await service.schedule(reminder('r0', 'azkar'), now: now);

      expect(result, isA<Success<void>>());
      expect(platform.scheduled, ['r0']);
      expect(store.items.length, 30);
    });

    test('allows another reminder under the schedulable cap', () async {
      await service.schedule(reminder('a1', 'azkar'), now: now);

      final result = await service.schedule(reminder('a2', 'azkar'), now: now);

      expect(result, isA<Success<void>>());
      expect(platform.scheduled, ['a1', 'a2']);
    });

    test('rejects empty weekdays without scheduling', () async {
      final result = await service.schedule(
        reminder('a', 'azkar', weekdays: {}),
        now: now,
      );

      expect(result, isA<FailureResult<void>>());
      expect(platform.scheduled, isEmpty);
      expect(store.items, isEmpty);
    });

    test('rejects an out-of-range weekday without scheduling', () async {
      final result = await service.schedule(
        reminder('a', 'azkar', weekdays: {8}),
        now: now,
      );

      expect(result, isA<FailureResult<void>>());
      expect(platform.scheduled, isEmpty);
      expect(store.items, isEmpty);
    });

    test('rejects an out-of-range hour without scheduling', () async {
      final result = await service.schedule(
        reminder('a', 'azkar', hour: 24),
        now: now,
      );

      expect(result, isA<FailureResult<void>>());
      expect(platform.scheduled, isEmpty);
      expect(store.items, isEmpty);
    });

    test('two overlapping schedules cannot both pass the cap', () async {
      store.items.addAll(List.generate(24, (i) => reminder('r$i', 'azkar')));

      final first = service.schedule(reminder('raceA', 'azkar'), now: now);
      final second = service.schedule(reminder('raceB', 'azkar'), now: now);
      final results = await Future.wait([first, second]);

      expect(results.whereType<Success<void>>(), hasLength(1));
      expect(results.whereType<FailureResult<void>>(), hasLength(1));
      expect(store.items.length, 25);
      // The loser reached the platform, then was rolled back by the recheck.
      expect(platform.cancelled, hasLength(1));
      expect(logger.messages, isEmpty);
    });
  });

  group('permissions', () {
    test(
      'requestNotificationPermission returns a failure and logs when the platform throws',
      () async {
        platform.failPermissionRequest = true;

        final result = await service.requestNotificationPermission();

        expect(result, isA<FailureResult<bool>>());
        expect(
          logger.messages,
          ['NotificationService: requestNotificationPermission failed'],
        );
        expect(logger.errors.single, isA<StateError>());
        expect(logger.stackTraces.single, isNotNull);
      },
    );

    test(
      'hasNotificationPermission returns false and logs on platform throw',
      () async {
        platform.failPermissionStatus = true;

        expect(await service.hasNotificationPermission(), isFalse);
        expect(logger.messages, [
          'NotificationService: hasNotificationPermission failed',
        ]);
        expect(logger.errors.single, isA<StateError>());
      },
    );

    test('canScheduleExact returns false and logs on platform throw', () async {
      platform.exactCheckError = true;

      expect(await service.canScheduleExact(), isFalse);
      expect(logger.messages, [
        'NotificationService: canScheduleExact failed',
      ]);
      expect(logger.errors.single, isA<StateError>());
    });

    test(
      'requestExactAlarms logs and does not throw on platform throw',
      () async {
        platform.failExactRequest = true;

        await service.requestExactAlarms();

        expect(logger.messages, [
          'NotificationService: requestExactAlarms failed',
        ]);
        expect(logger.errors.single, isA<StateError>());
      },
    );
  });

  group('initialize', () {
    test('logs and does not throw when the platform fails', () async {
      platform.failInitialize = true;

      await service.initialize();

      expect(logger.messages, ['NotificationService: initialize failed']);
      expect(logger.errors.single, isA<StateError>());
      expect(logger.stackTraces.single, isNotNull);
    });
  });

  group('settings', () {
    test(
      'openNotificationSettings logs and does not throw on failure',
      () async {
        platform.failOpenSettings = true;

        await service.openNotificationSettings();

        expect(
          logger.messages,
          ['NotificationService: openNotificationSettings failed'],
        );
        expect(logger.errors.single, isA<StateError>());
      },
    );
  });

  group('cancel', () {
    test('removes the reminder from the platform and the store', () async {
      await service.schedule(reminder('a', 'azkar'), now: now);

      await service.cancel('a');

      expect(platform.cancelled, ['a']);
      expect(store.items, isEmpty);
    });

    test('still clears the store and logs when the platform throws', () async {
      await service.schedule(reminder('a', 'azkar'), now: now);
      platform.failingCancelIds.add('a');

      await service.cancel('a');

      expect(logger.messages, ['NotificationService: cancel failed']);
      expect(logger.errors.single, isA<StateError>());
      expect(store.items, isEmpty);
    });
  });

  group('rescheduleAll', () {
    test('re-registers stored reminders', () async {
      await service.schedule(reminder('a1', 'azkar'), now: now);
      platform.scheduled.clear();

      await service.rescheduleAll(now: now);

      expect(platform.scheduled, ['a1']);
    });

    test('logs one failure and keeps restoring the rest', () async {
      await service.schedule(reminder('a1', 'azkar'), now: now);
      await service.schedule(reminder('a2', 'azkar'), now: now);
      platform.scheduled.clear();
      platform.failingScheduleId = 'a1';

      await service.rescheduleAll(now: now);

      expect(platform.scheduled, ['a2']);
      expect(logger.messages, ['NotificationService: reschedule failed']);
      expect(logger.errors.single, isA<StateError>());
    });

    test('resolves exact once and saves once', () async {
      await service.schedule(reminder('a1', 'azkar'), now: now);
      await service.schedule(reminder('a2', 'azkar'), now: now);
      await service.schedule(reminder('a3', 'azkar'), now: now);
      platform.scheduled.clear();
      platform.exactQueryCount = 0;
      store.saveCount = 0;

      await service.rescheduleAll(now: now);

      expect(platform.scheduled, ['a1', 'a2', 'a3']);
      expect(platform.exactQueryCount, 1);
      expect(store.saveCount, 1);
      expect(store.items.length, 3);
    });

    test('cancels platform schedules when persisting fails', () async {
      await service.schedule(reminder('a1', 'azkar'), now: now);
      await service.schedule(reminder('a2', 'azkar'), now: now);
      platform.scheduled.clear();
      platform.cancelled.clear();
      store.failSave = true;

      await service.rescheduleAll(now: now);

      expect(platform.cancelled, ['a1', 'a2']);
      expect(logger.messages, ['NotificationService: reschedule failed']);
    });
  });

  group('refreshAfterPermissionChange', () {
    test('reschedules with the current mode', () async {
      await service.schedule(reminder('a1', 'azkar'), now: now);
      platform.exactAvailable = false;
      platform.exactModes.clear();

      final exact = await service.refreshAfterPermissionChange(now: now);

      expect(exact, isFalse);
      expect(platform.exactModes, [false]);
    });

    test('returns false and logs when the exact check throws', () async {
      platform.exactCheckError = true;

      final exact = await service.refreshAfterPermissionChange(now: now);

      expect(exact, isFalse);
      expect(
        logger.messages,
        ['NotificationService: canScheduleExact failed'],
      );
      expect(logger.errors.single, isA<StateError>());
    });
  });

  group('battery optimization', () {
    test('reports an exempt app', () async {
      battery.ignoring = true;

      final result = await service.isIgnoringBatteryOptimizations();

      expect(result, isA<Success<bool>>());
      expect((result as Success<bool>).data, isTrue);
    });

    test('reports a non-exempt app', () async {
      battery.ignoring = false;

      final result = await service.isIgnoringBatteryOptimizations();

      expect(result, isA<Success<bool>>());
      expect((result as Success<bool>).data, isFalse);
    });

    test('returns success when the exemption request is granted', () async {
      battery.requestResult = true;

      final result = await service.requestIgnoreBatteryOptimizations();

      expect(result, isA<Success<void>>());
      expect(logger.messages, isEmpty);
    });

    test(
      'returns a failure without logging when the request is denied',
      () async {
        battery.requestResult = false;

        final result = await service.requestIgnoreBatteryOptimizations();

        expect(result, isA<FailureResult<void>>());
        expect(logger.messages, isEmpty);
      },
    );

    test(
      'logs once and returns a failure when the status check throws',
      () async {
        battery.failStatus = true;

        final result = await service.isIgnoringBatteryOptimizations();

        expect(result, isA<FailureResult<bool>>());
        expect(
          logger.messages,
          ['NotificationService: isIgnoringBatteryOptimizations failed'],
        );
        expect(logger.errors.single, isA<StateError>());
        expect(logger.stackTraces.single, isNotNull);
      },
    );

    test('logs once and returns a failure when the request throws', () async {
      battery.failRequest = true;

      final result = await service.requestIgnoreBatteryOptimizations();

      expect(result, isA<FailureResult<void>>());
      expect(
        logger.messages,
        ['NotificationService: requestIgnoreBatteryOptimizations failed'],
      );
      expect(logger.errors.single, isA<StateError>());
      expect(logger.stackTraces.single, isNotNull);
    });
  });
}

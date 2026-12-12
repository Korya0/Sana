import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_state.dart';

class _FakeRepository implements AzkarReminderRepository {
  _FakeRepository(this.log);

  final List<String> log;
  final List<AzkarReminderEntity> items = <AzkarReminderEntity>[];
  bool deleteByCategoryFailure = false;
  bool loadFailure = false;
  bool saveFailure = false;
  bool deleteFailure = false;

  @override
  Future<Result<List<AzkarReminderEntity>>> load() async => loadFailure
      ? const Result.failure(CacheFailure(message: 'load failed'))
      : Success(List.unmodifiable(items));

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async {
    log.add('repository.save');
    if (saveFailure) {
      return const Result.failure(CacheFailure(message: 'save failed'));
    }
    items
      ..removeWhere((item) => item.notificationId == reminder.notificationId)
      ..add(reminder);
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(String notificationId) async {
    log.add('repository.delete');
    if (deleteFailure) {
      return const Result.failure(CacheFailure(message: 'delete failed'));
    }
    items.removeWhere((item) => item.notificationId == notificationId);
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteByCategory(String categoryId) async {
    log.add('repository.deleteByCategory');
    if (deleteByCategoryFailure) {
      return const Result.failure(
        CacheFailure(message: 'تعذّر حذف التذكير'),
      );
    }
    items.removeWhere((item) => item.categoryId == categoryId);
    return const Success(null);
  }
}

class _FakePlatform implements NotificationPlatform {
  _FakePlatform(this.log);

  final List<String> log;
  final List<String> cancelled = <String>[];
  final List<AppNotification> scheduled = <AppNotification>[];
  bool permissionGranted = true;
  bool scheduleError = false;
  bool exactAllowed = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => permissionGranted;

  @override
  Future<bool> requestNotificationPermission() async => permissionGranted;

  @override
  Future<bool> canScheduleExactNotifications() async => exactAllowed;

  @override
  Future<void> requestExactAlarmsPermission() async => exactAllowed = true;

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {
    log.add('platform.schedule');
    if (scheduleError) {
      // Fails once, so the reconciliation retry can be observed.
      scheduleError = false;
      throw StateError('schedule failed');
    }
    scheduled.add(notification);
  }

  @override
  Future<void> cancel(String id) async {
    log.add('platform.cancel');
    cancelled.add(id);
  }
}

class _FakeNotificationStore implements NotificationStore {
  final List<AppNotification> items = <AppNotification>[];

  @override
  List<AppNotification> load() => List.unmodifiable(items);

  @override
  Future<void> save(List<AppNotification> notifications) async {
    items
      ..clear()
      ..addAll(notifications);
  }
}

class _FakeBatteryOptimization implements BatteryOptimizationPlatform {
  bool ignoring = true;
  bool grantOnRequest = true;
  bool throwOnCheck = false;
  int requests = 0;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (throwOnCheck) throw StateError('battery check failed');
    return ignoring;
  }

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    requests++;
    ignoring = grantOnRequest;
    return grantOnRequest;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> log;
  late _FakeRepository repository;
  late _FakePlatform platform;
  late _FakeBatteryOptimization battery;
  late AzkarRemindersCubit cubit;
  final now = DateTime.utc(2026, 11, 29, 6);

  group('AzkarRemindersCubit', () {
    setUp(() {
      log = <String>[];
      repository = _FakeRepository(log);
      platform = _FakePlatform(log);
      battery = _FakeBatteryOptimization();
      cubit = AzkarRemindersCubit(
        repository: repository,
        notificationService: NotificationService(
          platform: platform,
          store: _FakeNotificationStore(),
          logger: const AppLogger(),
          batteryOptimization: battery,
        ),
      );
    });

    tearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      await cubit.close();
    });

    Future<void> saveMorning() => cubit.save(
      categoryId: 'morning',
      categoryName: 'Morning',
      hour: 8,
      minute: 0,
      weekdays: const {1},
      now: now,
    );

    test(
      'saved notification carries the category payload for tap navigation',
      () async {
        await cubit.save(
          categoryId: 'morning',
          categoryName: 'Morning',
          hour: 8,
          minute: 0,
          weekdays: const {1},
          now: now,
        );

        expect(platform.scheduled.single.payload, 'azkar:morning');
      },
    );

    test('save persists the reminder before scheduling it', () async {
      await saveMorning();

      expect(log, ['repository.save', 'platform.schedule']);
    });

    test('save adds a reminder and emits ready state', () async {
      await cubit.save(
        categoryId: 'morning',
        categoryName: 'Morning',
        hour: 8,
        minute: 0,
        weekdays: const {1, 2, 3, 4, 5},
        now: now,
      );

      expect(repository.items, hasLength(1));
      expect(cubit.state.reminders, hasLength(1));
      expect(cubit.state, isA<AzkarRemindersReady>());
    });

    test('load failure emits a failure state with the message', () async {
      repository.loadFailure = true;

      await cubit.load();

      expect(cubit.state, isA<AzkarRemindersFailure>());
      expect(
        (cubit.state as AzkarRemindersFailure).failure.message,
        'load failed',
      );
    });

    test('save reports a repository failure without scheduling', () async {
      repository.saveFailure = true;

      await saveMorning();

      expect(platform.scheduled, isEmpty);
      expect(cubit.state, isA<AzkarRemindersFailure>());
    });

    test(
      'a scheduling failure drops the saved reminder and its notification',
      () async {
        platform.scheduleError = true;

        await saveMorning();

        expect(repository.items, isEmpty);
        expect(platform.scheduled, isEmpty);
        expect(platform.cancelled, ['azkar_morning']);
        expect(cubit.state, isA<AzkarRemindersFailure>());
      },
    );

    test(
      'a scheduling failure while editing restores the previous reminder',
      () async {
        await saveMorning();
        platform.scheduleError = true;

        await cubit.save(
          categoryId: 'morning',
          categoryName: 'Morning edited',
          hour: 9,
          minute: 30,
          weekdays: const {2},
          now: now,
        );

        final restored = repository.items.single;
        expect(restored.categoryName, 'Morning');
        expect(restored.hour, 8);
        expect(restored.minute, 0);
        expect(restored.weekdays, {1});
        expect(platform.scheduled, hasLength(2));
      },
    );

    test('save rejects a sixth category', () async {
      for (var i = 0; i < 5; i++) {
        await cubit.save(
          categoryId: 'custom_$i',
          categoryName: 'C$i',
          hour: 8,
          minute: 0,
          weekdays: const {1},
          now: now,
        );
      }

      await cubit.save(
        categoryId: 'custom_5',
        categoryName: 'C5',
        hour: 9,
        minute: 0,
        weekdays: const {1},
        now: now,
      );

      expect(repository.items, hasLength(5));
      expect(cubit.state, isA<AzkarRemindersFailure>());
    });

    test(
      'canOpenReminderFor blocks a sixth category but allows existing ones',
      () async {
        for (var i = 0; i < 5; i++) {
          await cubit.save(
            categoryId: 'custom_$i',
            categoryName: 'C$i',
            hour: 8,
            minute: 0,
            weekdays: const {1},
            now: now,
          );
        }

        expect(cubit.canOpenReminderFor('custom_0'), isTrue);
        expect(cubit.canOpenReminderFor('custom_5'), isFalse);
        expect(cubit.canOpenReminderFor('after_prayer'), isFalse);
      },
    );

    test('save rejects an ineligible built-in category', () async {
      await cubit.save(
        categoryId: 'after_prayer',
        categoryName: 'أذكار بعد الصلاة',
        hour: 8,
        minute: 0,
        weekdays: const {1},
        now: now,
      );

      expect(repository.items, isEmpty);
      expect(cubit.state, isA<AzkarRemindersFailure>());
    });

    test('delete removes the record before cancelling the schedule', () async {
      await saveMorning();
      log.clear();

      await cubit.delete('azkar_morning');

      expect(log, ['repository.delete', 'platform.cancel']);
      expect(platform.cancelled, ['azkar_morning']);
      expect(repository.items, isEmpty);
    });

    test('a delete failure keeps the schedule untouched', () async {
      await saveMorning();
      repository.deleteFailure = true;
      log.clear();

      await cubit.delete('azkar_morning');

      expect(platform.cancelled, isEmpty);
      expect(repository.items, hasLength(1));
      expect(cubit.state, isA<AzkarRemindersFailure>());
    });

    test(
      'preparePermission emits permissionRequired when not granted',
      () async {
        platform.permissionGranted = false;

        await cubit.preparePermission();

        expect(cubit.state, isA<AzkarRemindersPermissionRequired>());
      },
    );

    test(
      'preparePermission emits battery guidance when optimization is on',
      () async {
        battery.ignoring = false;

        await cubit.preparePermission();

        final state = cubit.state as AzkarRemindersGuidance;
        expect(state.needsBatteryOptimization, isTrue);
      },
    );

    test('requesting the exemption rechecks and becomes ready', () async {
      battery.ignoring = false;
      await cubit.preparePermission();

      await cubit.requestBatteryOptimizationExemption();

      expect(battery.requests, 1);
      expect(cubit.state, isA<AzkarRemindersReady>());
    });

    test('a denied exemption stays on the guidance instead of lying', () async {
      battery
        ..ignoring = false
        ..grantOnRequest = false;
      await cubit.preparePermission();

      await cubit.requestBatteryOptimizationExemption();

      expect(cubit.state, isA<AzkarRemindersFailure>());
    });

    test('a battery check failure is surfaced', () async {
      battery.throwOnCheck = true;

      await cubit.preparePermission();

      expect(cubit.state, isA<AzkarRemindersFailure>());
      expect(
        (cubit.state as AzkarRemindersFailure).failure.message,
        isNotEmpty,
      );
    });

    test(
      'exact alarm guidance appears on Android and clears after granting',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        platform.exactAllowed = false;

        await cubit.preparePermission();
        expect((cubit.state as AzkarRemindersGuidance).needsExactAlarm, isTrue);

        await cubit.requestExactAlarms();

        expect(platform.exactAllowed, isTrue);
        expect(cubit.state, isA<AzkarRemindersReady>());
      },
    );

    test('resumed lifecycle rechecks permission after settings', () async {
      platform.permissionGranted = false;

      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<AzkarRemindersPermissionRequired>());
    });

    test(
      'save refuses to schedule when notification permission is missing',
      () async {
        platform.permissionGranted = false;

        await cubit.save(
          categoryId: 'morning',
          categoryName: 'Morning',
          hour: 8,
          minute: 0,
          weekdays: const {1},
          now: now,
        );

        expect(repository.items, isEmpty);
        expect(cubit.state, isA<AzkarRemindersPermissionRequired>());
      },
    );

    test('requestPermission emits ready when permission is granted', () async {
      await cubit.requestPermission();

      expect(cubit.state, isA<AzkarRemindersReady>());
    });

    test('requestPermission emits failure when permission is denied', () async {
      platform.permissionGranted = false;

      await cubit.requestPermission();

      expect(cubit.state, isA<AzkarRemindersFailure>());
    });

    test(
      'resuming after denial stays on denied state until permission is granted',
      () async {
        platform.permissionGranted = false;
        await cubit.requestPermission();
        expect(cubit.state, isA<AzkarRemindersFailure>());

        cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state, isA<AzkarRemindersFailure>());

        platform.permissionGranted = true;
        cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state, isA<AzkarRemindersReady>());
      },
    );

    test('deleteByCategory removes the records before cancelling', () async {
      await saveMorning();
      log.clear();

      final result = await cubit.deleteByCategory('morning');

      expect(result, isA<Success<void>>());
      expect(log, ['repository.deleteByCategory', 'platform.cancel']);
      expect(platform.cancelled, ['azkar_morning']);
      expect(repository.items, isEmpty);
    });

    test('deleteByCategory failure reports and keeps the schedule', () async {
      await saveMorning();
      repository.deleteByCategoryFailure = true;
      log.clear();

      final result = await cubit.deleteByCategory('morning');

      expect(result, isA<FailureResult<void>>());
      expect(platform.cancelled, isEmpty);
      expect(cubit.state, isA<AzkarRemindersFailure>());
    });
  });
}

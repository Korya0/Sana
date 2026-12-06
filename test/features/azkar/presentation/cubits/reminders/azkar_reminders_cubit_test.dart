import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_state.dart';

class _FakeRepository implements AzkarReminderRepository {
  final List<AzkarReminderEntity> items = <AzkarReminderEntity>[];
  bool deleteByCategoryFailure = false;

  @override
  Result<List<AzkarReminderEntity>> load() => Success(List.unmodifiable(items));

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async {
    items
      ..removeWhere((item) => item.notificationId == reminder.notificationId)
      ..add(reminder);
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(String notificationId) async {
    items.removeWhere((item) => item.notificationId == notificationId);
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteByCategory(String categoryId) async {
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
  final List<String> cancelled = <String>[];
  final List<AppNotification> scheduled = <AppNotification>[];
  bool permissionGranted = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => permissionGranted;

  @override
  Future<bool> requestNotificationPermission() async => permissionGranted;

  @override
  Future<bool> canScheduleExactNotifications() async => true;

  @override
  Future<void> requestExactAlarmsPermission() async {}

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async => scheduled.add(notification);

  @override
  Future<void> cancel(String id) async => cancelled.add(id);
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeRepository repository;
  late _FakePlatform platform;
  late AzkarRemindersCubit cubit;
  final now = DateTime.utc(2026, 11, 29, 6);

  setUp(() {
    repository = _FakeRepository();
    platform = _FakePlatform();
    cubit = AzkarRemindersCubit(
      repository: repository,
      notificationService: NotificationService(
        platform: platform,
        store: _FakeNotificationStore(),
        logger: const AppLogger(),
      ),
    );
  });

  tearDown(() => cubit.close());

  test('saved notification carries the category payload for tap navigation',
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

  test('canOpenReminderFor blocks a sixth category but allows existing ones', () async {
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
  });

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

  test('delete cancels the shared schedule and removes the reminder', () async {
    await cubit.save(
      categoryId: 'morning',
      categoryName: 'Morning',
      hour: 8,
      minute: 0,
      weekdays: const {1},
      now: now,
    );

    await cubit.delete('azkar_morning');

    expect(platform.cancelled, ['azkar_morning']);
    expect(repository.items, isEmpty);
  });

  test('preparePermission emits permissionRequired when not granted', () async {
    platform.permissionGranted = false;

    await cubit.preparePermission();

    expect(cubit.state, isA<AzkarRemindersPermissionRequired>());
  });

  test('resumed lifecycle rechecks permission after settings', () async {
    platform.permissionGranted = false;

    cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, isA<AzkarRemindersPermissionRequired>());
  });

  test('save refuses to schedule when notification permission is missing',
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
  });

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

  test('deleteByCategory cancels every reminder of that category', () async {
    await cubit.save(
      categoryId: 'morning',
      categoryName: 'Morning',
      hour: 8,
      minute: 0,
      weekdays: const {1},
      now: now,
    );

    final result = await cubit.deleteByCategory('morning');

    expect(result, isA<Success<void>>());
    expect(platform.cancelled, ['azkar_morning']);
    expect(repository.items, isEmpty);
  });

  test('deleteByCategory reports a repository failure', () async {
    await cubit.save(
      categoryId: 'morning',
      categoryName: 'Morning',
      hour: 8,
      minute: 0,
      weekdays: const {1},
      now: now,
    );
    repository.deleteByCategoryFailure = true;

    final result = await cubit.deleteByCategory('morning');

    expect(result, isA<FailureResult<void>>());
    expect(cubit.state, isA<AzkarRemindersFailure>());
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/data/repositories/azkar_reminder_cleaner_impl.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';

void main() {
  late List<String> log;
  late _FakeRepository repository;
  late _FakePlatform platform;
  late AzkarReminderCleanerImpl cleaner;

  group('AzkarReminderCleanerImpl', () {
    setUp(() {
      log = [];
      repository = _FakeRepository(log);
      platform = _FakePlatform(log);
      cleaner = AzkarReminderCleanerImpl(
        repository,
        NotificationService(
          platform: platform,
          store: _FakeStore(),
          logger: const AppLogger(),
          batteryOptimization: _FakeBatteryOptimizationPlatform(),
        ),
      );
    });

    AzkarReminderEntity reminder(String categoryId) => AzkarReminderEntity(
      categoryId: categoryId,
      categoryName: categoryId,
      notificationId: 'azkar_$categoryId',
      hour: 7,
      minute: 0,
      weekdays: const {1},
    );

    test('deletes the records before cancelling their notifications', () async {
      repository.items
        ..add(reminder('morning'))
        ..add(reminder('evening'));

      final result = await cleaner.deleteByCategory('morning');

      expect(result, isA<Success<void>>());
      expect(log, ['repository.deleteByCategory', 'platform.cancel']);
      expect(platform.cancelled, ['azkar_morning']);
      expect(
        repository.items.map((item) => item.categoryId),
        ['evening'],
      );
    });

    test('a failed delete keeps the schedule untouched', () async {
      repository
        ..items.add(reminder('morning'))
        ..deleteByCategoryFailure = true;

      final result = await cleaner.deleteByCategory('morning');

      expect(result, isA<FailureResult<void>>());
      expect(platform.cancelled, isEmpty);
      expect(repository.items, hasLength(1));
    });
  });
}

class _FakeRepository implements AzkarReminderRepository {
  _FakeRepository(this.log);

  final List<String> log;
  final List<AzkarReminderEntity> items = [];
  bool deleteByCategoryFailure = false;

  @override
  Future<Result<List<AzkarReminderEntity>>> load() async =>
      Success(List.unmodifiable(items));

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async =>
      const Success(null);

  @override
  Future<Result<void>> delete(String notificationId) async =>
      const Success(null);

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
  final List<String> cancelled = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactNotifications() async => true;

  @override
  Future<void> requestExactAlarmsPermission() async {}

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> cancel(String id) async {
    log.add('platform.cancel');
    cancelled.add(id);
  }

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {}
}

class _FakeStore implements NotificationStore {
  List<AppNotification> items = [];

  @override
  List<AppNotification> load() => List.unmodifiable(items);

  @override
  Future<void> save(List<AppNotification> notifications) async {
    items = notifications;
  }
}

class _FakeBatteryOptimizationPlatform implements BatteryOptimizationPlatform {
  @override
  Future<bool> isIgnoringBatteryOptimizations() async => true;

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async => true;
}

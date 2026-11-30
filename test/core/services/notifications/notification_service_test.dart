import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';

class _FakePlatform implements NotificationPlatform {
  final List<String> scheduled = <String>[];
  final List<String> cancelled = <String>[];
  final List<bool> exactModes = <bool>[];
  bool exactAvailable = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactNotifications() async => exactAvailable;

  @override
  Future<void> requestExactAlarmsPermission() async {}

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {
    scheduled.add(notification.id);
    exactModes.add(exact);
  }

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> cancel(String id) async => cancelled.add(id);
}

class _FakeStore implements NotificationStore {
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

AppNotification reminder(String id, String owner) => AppNotification(
      id: id,
      owner: owner,
      title: 'title',
      body: 'body',
      hour: 8,
      minute: 0,
      weekdays: const {1, 2, 3, 4, 5, 6, 7},
    );

void main() {
  late _FakePlatform platform;
  late _FakeStore store;
  late NotificationService service;
  final now = DateTime.utc(2026, 11, 28, 6);

  setUp(() {
    platform = _FakePlatform();
    store = _FakeStore();
    service = NotificationService(
      platform: platform,
      store: store,
      logger: const AppLogger(),
    );
  });

  test('schedule replaces an existing id before adding the new one', () async {
    await service.schedule(reminder('a', 'azkar'), now: now);
    await service.schedule(reminder('a', 'azkar'), now: now);

    expect(platform.cancelled, ['a']);
    expect(platform.scheduled, ['a', 'a']);
    expect(store.items.length, 1);
  });

  test('schedule uses inexact mode when exact alarms are unavailable', () async {
    platform.exactAvailable = false;

    final result = await service.schedule(reminder('b', 'quran'), now: now);

    expect(result, isA<Success<void>>());
    expect(platform.exactModes, [false]);
  });

  test('cancelByOwner cancels and removes all owner reminders', () async {
    await service.schedule(reminder('a1', 'azkar'), now: now);
    await service.schedule(reminder('q1', 'quran'), now: now);

    await service.cancelByOwner('azkar');

    expect(platform.cancelled, contains('a1'));
    expect(store.items.map((item) => item.id), ['q1']);
  });

  test('rescheduleAll re-registers stored reminders', () async {
    await service.schedule(reminder('a1', 'azkar'), now: now);
    platform.scheduled.clear();

    await service.rescheduleAll(now: now);

    expect(platform.scheduled, ['a1']);
  });

  test('refreshAfterPermissionChange reschedules with the current mode', () async {
    await service.schedule(reminder('a1', 'azkar'), now: now);
    platform.exactAvailable = false;
    platform.exactModes.clear();

    final exact = await service.refreshAfterPermissionChange(now: now);

    expect(exact, isFalse);
    expect(platform.exactModes, [false]);
  });
}

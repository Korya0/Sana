import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/key_value_notification_store.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';

class _FakePlatform implements NotificationPlatform {
  final List<String> scheduled = <String>[];
  final List<String> cancelled = <String>[];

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
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async =>
      scheduled.add(notification.id);

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> cancel(String id) async => cancelled.add(id);
}

class _FakeKeyValueStore implements AppKeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('schedule, cancel and reschedule a reminder on device', (
    tester,
  ) async {
    final platform = _FakePlatform();
    final store = KeyValueNotificationStore(_FakeKeyValueStore());
    final service = NotificationService(
      platform: platform,
      store: store,
      logger: const AppLogger(),
    );

    const reminder = AppNotification(
      id: 'azkar-morning',
      owner: 'azkar',
      title: 'title',
      body: 'body',
      hour: 8,
      minute: 0,
      weekdays: {1, 2, 3, 4, 5, 6, 7},
    );
    final now = DateTime.now();

    await service.schedule(reminder, now: now);
    expect(platform.scheduled, hasLength(1));
    expect(store.load(), hasLength(1));

    await service.cancel(reminder.id);
    expect(platform.cancelled, contains('azkar-morning'));
    expect(store.load(), isEmpty);

    await service.schedule(reminder, now: now);
    platform.scheduled.clear();
    await service.rescheduleAll(now: now);
    expect(platform.scheduled, hasLength(1));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
    );
    expect(tester.takeException(), isNull);
  });
}

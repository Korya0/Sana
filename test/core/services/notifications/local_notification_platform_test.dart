import 'dart:ui' show Brightness;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/local_notification_platform.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class _FakePlugin extends Fake implements FlutterLocalNotificationsPlugin {
  NotificationDetails? details;
  AndroidScheduleMode? mode;
  final List<int> cancelled = <int>[];

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    details = notificationDetails;
    mode = androidScheduleMode;
  }

  @override
  Future<void> cancel({required int id, String? tag}) async =>
      cancelled.add(id);
}

AppNotification _notification() => const AppNotification(
  id: 'n1',
  owner: 'azkar',
  title: 'title',
  body: 'body',
  hour: 8,
  minute: 0,
  weekdays: {},
);

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  group('zonedSchedule', () {
    test(
      'uses green accent and the large icon resource in a light device theme',
      () async {
        final plugin = _FakePlugin();
        final platform = LocalNotificationPlatform(
          plugin,
          deviceBrightness: () => Brightness.light,
        );

        await platform.zonedSchedule(_notification(), DateTime(2030), true);

        final android = plugin.details!.android!;
        expect(android.color, AppColorsLight.primary);
        expect(android.color!.toARGB32(), 0xFF2E7D32);
        final icon = android.largeIcon! as DrawableResourceAndroidBitmap;
        expect(icon.data, NotificationConstants.largeIcon);
        expect(icon.data, '@drawable/ic_notification_large');
        expect(android.channelId, NotificationConstants.channelId);
        expect(plugin.mode, AndroidScheduleMode.exactAllowWhileIdle);
      },
    );

    test('uses gold accent in a dark device theme', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        deviceBrightness: () => Brightness.dark,
      );

      await platform.zonedSchedule(_notification(), DateTime(2030), false);

      final android = plugin.details!.android!;
      expect(android.color, AppColorsDark.primary);
      expect(android.color!.toARGB32(), 0xFFD4AF37);
      expect(plugin.mode, AndroidScheduleMode.inexactAllowWhileIdle);
    });
  });

  group('cancel', () {
    test('cancels the platform id of the notification', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(plugin);

      await platform.cancel('n1');

      expect(plugin.cancelled, <int>[resolveNotificationPlatformId('n1')]);
    });
  });
}

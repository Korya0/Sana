import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/local_notification_platform.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class _FakePlugin extends Fake implements FlutterLocalNotificationsPlugin {
  NotificationDetails? details;
  AndroidScheduleMode? mode;
  DateTimeComponents? repeat;
  tz.TZDateTime? scheduledDate;
  bool initializeCalled = false;
  bool launchDetailsQueried = false;
  NotificationAppLaunchDetails? launchDetails;
  InitializationSettings? initializationSettings;
  DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse;
  final List<int> cancelled = <int>[];

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    initializeCalled = true;
    initializationSettings = settings;
    this.onDidReceiveNotificationResponse = onDidReceiveNotificationResponse;
    return true;
  }

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async {
    launchDetailsQueried = true;
    return launchDetails;
  }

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
    this.scheduledDate = scheduledDate;
    details = notificationDetails;
    mode = androidScheduleMode;
    repeat = matchDateTimeComponents;
  }

  @override
  Future<void> cancel({required int id, String? tag}) async =>
      cancelled.add(id);

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() => null;
}

AppNotification _notification({Set<int> weekdays = const {}}) =>
    AppNotification(
      id: 'n1',
      owner: 'azkar',
      title: 'title',
      body: 'body',
      hour: 8,
      minute: 0,
      weekdays: weekdays,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String mockTimezoneIdentifier = 'Etc/UTC';
  var timezoneCallCount = 0;

  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  setUp(() {
    mockTimezoneIdentifier = 'Etc/UTC';
    timezoneCallCount = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_timezone'),
      (call) async {
        timezoneCallCount++;
        return mockTimezoneIdentifier;
      },
    );
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_timezone'),
      null,
    );
  });

  group('initialize', () {
    test(
      'initializes the plugin without touching navigation or timezone '
      'when there are no launch details',
      () async {
        final plugin = _FakePlugin();
        final navigation = NotificationNavigation();
        final dispatched = <String>[];
        navigation.register(
          'azkar',
          (target, router) => dispatched.add(target),
        );
        final platform = LocalNotificationPlatform(
          plugin,
          navigation: navigation,
        );

        await platform.initialize();

        expect(plugin.initializeCalled, isTrue);
        expect(plugin.launchDetailsQueried, isTrue);
        expect(plugin.onDidReceiveNotificationResponse, isNotNull);
        expect(navigation.pendingPayload, isNull);
        expect(dispatched, isEmpty);
        // Lazy timezone loading: initialize must not resolve the zone.
        expect(timezoneCallCount, 0);
      },
    );

    test(
      'stores the launch payload as pending without dispatching it',
      () async {
        final plugin = _FakePlugin()
          ..launchDetails = const NotificationAppLaunchDetails(
            true,
            notificationResponse: NotificationResponse(
              notificationResponseType:
                  NotificationResponseType.selectedNotification,
              payload: 'azkar:morning',
            ),
          );
        final navigation = NotificationNavigation();
        final dispatched = <String>[];
        navigation.register(
          'azkar',
          (target, router) => dispatched.add(target),
        );
        final platform = LocalNotificationPlatform(
          plugin,
          navigation: navigation,
        );

        await platform.initialize();

        expect(plugin.initializeCalled, isTrue);
        expect(plugin.launchDetailsQueried, isTrue);
        expect(navigation.pendingPayload, 'azkar:morning');
        expect(dispatched, isEmpty);
        expect(timezoneCallCount, 0);
      },
    );
  });

  group('zonedSchedule', () {
    test(
      'uses green accent and the large icon resource in a light device theme',
      () async {
        final plugin = _FakePlugin();
        final platform = LocalNotificationPlatform(
          plugin,
          navigation: NotificationNavigation(),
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
        expect(android.channelId, 'sana_reminders');
        expect(plugin.mode, AndroidScheduleMode.exactAllowWhileIdle);
        expect(plugin.scheduledDate!.location.name, 'Etc/UTC');
        expect(timezoneCallCount, 1);
      },
    );

    test('uses gold accent in a dark device theme', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
        deviceBrightness: () => Brightness.dark,
      );

      await platform.zonedSchedule(_notification(), DateTime(2030), false);

      final android = plugin.details!.android!;
      expect(android.color, AppColorsDark.primary);
      expect(android.color!.toARGB32(), 0xFFD4AF37);
      expect(plugin.mode, AndroidScheduleMode.inexactAllowWhileIdle);
    });

    test('re-reads the device timezone before each zonedSchedule', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
      );

      mockTimezoneIdentifier = 'Africa/Cairo';
      await platform.zonedSchedule(_notification(), DateTime(2030), true);
      expect(plugin.scheduledDate!.location.name, 'Africa/Cairo');

      mockTimezoneIdentifier = 'Etc/UTC';
      await platform.zonedSchedule(_notification(), DateTime(2030), true);
      expect(plugin.scheduledDate!.location.name, 'Etc/UTC');
      expect(timezoneCallCount, 2);
    });
  });

  group('recurrence', () {
    test('repeats daily when every weekday is selected', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
      );

      await platform.zonedSchedule(
        _notification(weekdays: {1, 2, 3, 4, 5, 6, 7}),
        DateTime(2030),
        true,
      );

      expect(plugin.repeat, DateTimeComponents.time);
    });

    test('repeats weekly for a single weekday', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
      );

      await platform.zonedSchedule(
        _notification(weekdays: {3}),
        DateTime(2030),
        true,
      );

      expect(plugin.repeat, DateTimeComponents.dayOfWeekAndTime);
    });

    test('stays one-shot for several weekdays', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
      );

      await platform.zonedSchedule(
        _notification(weekdays: {1, 3}),
        DateTime(2030),
        true,
      );

      expect(plugin.repeat, isNull);
    });

    test('stays one-shot without weekdays', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
      );

      await platform.zonedSchedule(_notification(), DateTime(2030), true);

      expect(plugin.repeat, isNull);
    });
  });

  group('cancel', () {
    test('cancels the platform id of the notification', () async {
      final plugin = _FakePlugin();
      final platform = LocalNotificationPlatform(
        plugin,
        navigation: NotificationNavigation(),
      );

      await platform.cancel('n1');

      expect(plugin.cancelled, <int>[resolveNotificationPlatformId('n1')]);
    });
  });

  group('exact alarms', () {
    test('reports no exact alarms without an Android implementation', () async {
      final platform = LocalNotificationPlatform(
        _FakePlugin(),
        navigation: NotificationNavigation(),
      );

      expect(await platform.canScheduleExactNotifications(), isFalse);
      await platform.requestExactAlarmsPermission();
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/domain/repositories/dhikr_repeat_repository.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';

class _FakeRepository implements DhikrRepeatRepository {
  DhikrRepeatSettingsEntity settings = const DhikrRepeatSettingsEntity();
  bool failLoad = false;
  bool failSave = false;
  bool failPreview = false;
  int cancelCount = 0;
  int previewCount = 0;
  int stopPreviewCount = 0;
  int resyncCount = 0;
  bool lastSaveResync = false;
  int confirmCount = 0;
  String? lastConfirmBody;
  DateTime? next = DateTime(2026, 3, 10, 12, 30);

  @override
  Future<Result<DhikrRepeatSettingsEntity>> load() async {
    if (failLoad) {
      return const FailureResult(UnknownFailure(message: 'load failed'));
    }
    return Success(settings);
  }

  @override
  Future<Result<DateTime?>> save(
    DhikrRepeatSettingsEntity value, {
    bool resync = false,
  }) async {
    lastSaveResync = resync;
    if (failSave) {
      return const FailureResult(UnknownFailure(message: 'save failed'));
    }
    settings = value;
    return Success(value.isEnabled ? next : null);
  }

  @override
  Future<Result<DateTime?>> resync() async {
    resyncCount++;
    return save(settings, resync: true);
  }

  @override
  Future<Result<bool>> confirm(
    DhikrRepeatSettingsEntity value,
    String body,
  ) async {
    confirmCount++;
    lastConfirmBody = body;
    return const Success(true);
  }

  @override
  Future<Result<void>> preview(String soundKey) async {
    if (failPreview) {
      return const FailureResult(
        UnknownFailure(message: AppStrings.dhikrRepeatPreviewError),
      );
    }
    previewCount++;
    return const Success(null);
  }

  @override
  Future<void> stopPreview() async => stopPreviewCount++;
}

class _FakePlatform implements NotificationPlatform {
  bool granted = true;
  bool exact = true;
  bool requestResult = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => granted;

  @override
  Future<bool> requestNotificationPermission() async {
    granted = requestResult;
    return requestResult;
  }

  @override
  Future<bool> canScheduleExactNotifications() async => exact;

  @override
  Future<void> requestExactAlarmsPermission() async => exact = true;

  @override
  Future<void> openNotificationSettings() async => granted = true;

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {}

  @override
  Future<void> cancel(String id) async {}
}

class _FakeStore implements NotificationStore {
  _FakeStore([List<AppNotification>? items])
    : items = items ?? <AppNotification>[];

  List<AppNotification> items;

  @override
  List<AppNotification> load() => items;

  @override
  Future<void> save(List<AppNotification> notifications) async =>
      items = notifications;
}

class _FakeBattery implements BatteryOptimizationPlatform {
  bool ignoring = true;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => ignoring;

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    ignoring = true;
    return true;
  }
}

AppNotification _reminder(String id) => AppNotification(
  id: id,
  owner: 'azkar',
  title: 't',
  body: 'b',
  hour: 8,
  minute: 0,
  weekdays: const <int>{1},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeRepository repository;
  late _FakePlatform platform;
  late _FakeStore store;
  late _FakeBattery battery;
  late DhikrRepeatCubit cubit;

  DhikrRepeatCubit build({List<AppNotification>? reminders}) {
    store = _FakeStore(reminders);
    return DhikrRepeatCubit(
      repository: repository,
      notificationService: NotificationService(
        platform: platform,
        store: store,
        logger: const AppLogger(),
        batteryOptimization: battery,
      ),
    );
  }

  setUp(() {
    repository = _FakeRepository();
    platform = _FakePlatform();
    battery = _FakeBattery();
    cubit = build();
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('load fills the ready state', () async {
    await cubit.load();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.settings, const DhikrRepeatSettingsEntity());
    expect(state.usedSlots, 0);
    expect(state.totalSlots, 25);
    expect(state.canEnable, isTrue);
    expect(state.needsNotificationPermission, isFalse);
    expect(state.nextFireAt, isNull);
  });

  test('load reports a failure', () async {
    repository.failLoad = true;

    await cubit.load();

    expect(cubit.state, isA<DhikrRepeatFailure>());
  });

  test('an enabled reminder resyncs and shows the next fire', () async {
    repository.settings = const DhikrRepeatSettingsEntity(isEnabled: true);

    await cubit.load();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.nextFireAt, DateTime(2026, 3, 10, 12, 30));
    expect(state.usedSlots, 1);
  });

  test('missing notification permission is reported first', () async {
    platform.granted = false;

    await cubit.load();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.needsNotificationPermission, isTrue);
    expect(state.needsExactAlarm, isFalse);
  });

  test('a full budget blocks enabling', () async {
    cubit = build(
      reminders: List<AppNotification>.generate(
        30,
        (index) => _reminder('r$index'),
      ),
    );

    await cubit.load();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.canEnable, isFalse);
    expect(state.usedSlots, 30);

    await cubit.setEnabled(true);

    expect(repository.settings.isEnabled, isFalse);
    expect(
      (cubit.state as DhikrRepeatReady).errorMessage,
      AppStrings.notificationLimitReached,
    );
  });

  test('turning the reminder on saves and reports the next fire', () async {
    await cubit.load();

    await cubit.setEnabled(true);

    final state = cubit.state as DhikrRepeatReady;
    expect(repository.settings.isEnabled, isTrue);
    expect(state.nextFireAt, DateTime(2026, 3, 10, 12, 30));
    expect(state.showSavedNotice, isTrue);
  });

  test('interval changes stay on the grid and persist', () async {
    await cubit.load();

    await cubit.setInterval(33);

    expect(repository.settings.intervalMinutes, 35);

    await cubit.setInterval(5);

    expect(repository.settings.intervalMinutes, 15);
  });

  test('the sound and the window persist', () async {
    await cubit.load();

    await cubit.setSound(DhikrRepeatSound.salawatNabi3);
    await cubit.setWindow(DhikrRepeatWindow.custom);
    await cubit.setCustomStart(1320);
    await cubit.setCustomEnd(360);

    expect(repository.settings.sound, DhikrRepeatSound.salawatNabi3);
    expect(repository.settings.window, DhikrRepeatWindow.custom);
    expect(repository.settings.customStartMinute, 1320);
    expect(repository.settings.customEndMinute, 360);
  });

  test('preview toggles on and off', () async {
    await cubit.load();

    await cubit.togglePreview(DhikrRepeatSound.salawatNabi2);
    expect(
      (cubit.state as DhikrRepeatReady).previewSound,
      DhikrRepeatSound.salawatNabi2,
    );
    expect(repository.previewCount, 1);

    await cubit.togglePreview(DhikrRepeatSound.salawatNabi2);
    expect((cubit.state as DhikrRepeatReady).previewSound, isNull);
    expect(repository.stopPreviewCount, greaterThanOrEqualTo(1));
  });

  test('a denied permission request shows the denied card', () async {
    platform
      ..granted = false
      ..requestResult = false;
    await cubit.load();

    await cubit.requestNotificationPermission();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.notificationDenied, isTrue);
    expect(state.needsNotificationPermission, isTrue);
  });

  test('a granted permission request clears the card', () async {
    platform
      ..granted = false
      ..requestResult = true;
    await cubit.load();

    await cubit.requestNotificationPermission();

    expect(
      (cubit.state as DhikrRepeatReady).needsNotificationPermission,
      isFalse,
    );
  });

  test('a save failure keeps the old settings and shows the error', () async {
    await cubit.load();
    repository.failSave = true;

    await cubit.setInterval(60);

    final state = cubit.state as DhikrRepeatReady;
    expect(state.settings.intervalMinutes, 30);
    expect(state.errorMessage, 'save failed');
  });

  test('clearError and clearSavedNotice reset their flags', () async {
    await cubit.load();
    await cubit.setEnabled(true);

    cubit
      ..clearSavedNotice()
      ..clearError();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.showSavedNotice, isFalse);
    expect(state.errorMessage, isNull);
  });

  test('the five slots kept for the adhan are never taken', () async {
    cubit = build(
      reminders: List<AppNotification>.generate(
        24,
        (index) => _reminder('r$index'),
      ),
    );

    await cubit.load();
    expect((cubit.state as DhikrRepeatReady).canEnable, isTrue);

    await cubit.close();
    cubit = build(
      reminders: List<AppNotification>.generate(
        25,
        (index) => _reminder('r$index'),
      ),
    );

    await cubit.load();
    final state = cubit.state as DhikrRepeatReady;
    expect(state.canEnable, isFalse);
    expect(state.usedSlots, 25);
  });

  test('a save while enabled confirms with the saved summary', () async {
    await cubit.load();
    await cubit.setEnabled(true);

    expect(repository.confirmCount, 1);
    expect(
      repository.lastConfirmBody,
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(1),
        AppStrings.dhikrRepeatIntervalEvery(30),
        AppStrings.dhikrRepeatWindowAllDay,
      ),
    );

    await cubit.setInterval(45);
    await cubit.setWindow(DhikrRepeatWindow.tenToTen);

    expect(repository.confirmCount, 3);
    expect(
      repository.lastConfirmBody,
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(1),
        AppStrings.dhikrRepeatIntervalEvery(45),
        AppStrings.dhikrRepeatWindowTenToTen,
      ),
    );
  });

  test('a custom window is confirmed with its two times', () async {
    await cubit.load();
    await cubit.setEnabled(true);
    await cubit.setWindow(DhikrRepeatWindow.custom);
    await cubit.setCustomStart(1320);
    await cubit.setCustomEnd(360);

    expect(
      repository.lastConfirmBody,
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(1),
        AppStrings.dhikrRepeatIntervalEvery(30),
        AppStrings.dhikrRepeatCustomSummary('22:00', '06:00'),
      ),
    );
  });

  test('turning the reminder off sends no confirmation', () async {
    await cubit.load();
    await cubit.setEnabled(true);
    final before = repository.confirmCount;

    await cubit.setEnabled(false);

    expect(repository.confirmCount, before);
  });

  test(
    'returning from settings re-reads the permissions and the chain',
    () async {
      platform.granted = false;
      repository.settings = const DhikrRepeatSettingsEntity(isEnabled: true);
      await cubit.load();
      expect(
        (cubit.state as DhikrRepeatReady).needsNotificationPermission,
        isTrue,
      );

      platform.granted = true;
      final before = repository.resyncCount;
      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();

      final state = cubit.state as DhikrRepeatReady;
      expect(state.needsNotificationPermission, isFalse);
      expect(repository.resyncCount, greaterThan(before));
      expect(state.nextFireAt, DateTime(2026, 3, 10, 12, 30));
    },
  );

  test('granting exact alarms re-arms the chain without moving it', () async {
    platform.exact = false;
    repository.settings = const DhikrRepeatSettingsEntity(isEnabled: true);
    await cubit.load();
    expect((cubit.state as DhikrRepeatReady).needsExactAlarm, isTrue);

    final before = repository.resyncCount;
    await cubit.requestExactAlarms();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.needsExactAlarm, isFalse);
    expect(repository.resyncCount, greaterThan(before));
    // The chain is asked to keep the pending time, so granting the permission
    // makes the alarm exact instead of postponing the reminder
    expect(repository.lastSaveResync, isTrue);
    expect(state.nextFireAt, DateTime(2026, 3, 10, 12, 30));
  });

  test('closing the cubit stops a running preview', () async {
    await cubit.load();
    await cubit.togglePreview(DhikrRepeatSound.salawatNabi1);

    await cubit.close();

    expect(repository.stopPreviewCount, greaterThanOrEqualTo(1));
  });
}

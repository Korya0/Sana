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
  int saveCount = 0;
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
    saveCount++;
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
  Future<Result<void>> preview(DhikrRepeatSound sound) async {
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
    expect(state.savedSettings, const DhikrRepeatSettingsEntity());
    expect(state.isDirty, isFalse);
    expect(state.canSave, isFalse);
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
  });

  test('missing notification permission is reported first', () async {
    platform.granted = false;

    await cubit.load();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.needsNotificationPermission, isTrue);
    expect(state.needsExactAlarm, isFalse);
  });

  test('the battery need is reported alongside the notification', () async {
    platform.granted = false;
    battery.ignoring = false;

    await cubit.load();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.needsNotificationPermission, isTrue);
    expect(state.needsBatteryOptimization, isTrue);
  });

  test('a change stays off the repository until it is saved', () async {
    await cubit.load();

    await cubit.setEnabled(true);
    await cubit.setInterval(45);
    await cubit.selectSound(DhikrRepeatSound.salawatNabi3);
    await cubit.setWindow(DhikrRepeatWindow.tenToTen);

    // Nothing saved itself
    expect(repository.settings, const DhikrRepeatSettingsEntity());
    expect(repository.confirmCount, 0);

    final state = cubit.state as DhikrRepeatReady;
    expect(state.settings.isEnabled, isTrue);
    expect(state.settings.intervalMinutes, 45);
    expect(state.isDirty, isTrue);
    expect(state.canSave, isTrue);
  });

  test('a save while enabled confirms with the saved summary', () async {
    await cubit.load();
    await cubit.setEnabled(true);
    await cubit.save();

    expect(repository.confirmCount, 1);
    expect(
      repository.lastConfirmBody,
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(4),
        AppStrings.dhikrRepeatIntervalEvery(30),
        AppStrings.dhikrRepeatWindowAllDay,
      ),
    );

    await cubit.setInterval(45);
    await cubit.setWindow(DhikrRepeatWindow.tenToTen);
    await cubit.save();

    expect(repository.confirmCount, 2);
    expect(
      repository.lastConfirmBody,
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(4),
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
    await cubit.save();

    expect(
      repository.lastConfirmBody,
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(4),
        AppStrings.dhikrRepeatIntervalEvery(30),
        AppStrings.dhikrRepeatCustomSummary('22:00', '06:00'),
      ),
    );
  });

  test('saving keeps the reminder state as set', () async {
    repository.settings = const DhikrRepeatSettingsEntity(isEnabled: true);
    await cubit.load();
    final before = repository.confirmCount;

    await cubit.setEnabled(false);
    await cubit.save();

    expect(repository.confirmCount, before);
    expect(repository.settings.isEnabled, isFalse);
  });

  test('turning the reminder on saves and reports the next fire', () async {
    await cubit.load();

    await cubit.setEnabled(true);
    await cubit.save();

    final state = cubit.state as DhikrRepeatReady;
    expect(repository.settings.isEnabled, isTrue);
    expect(state.savedSettings.isEnabled, isTrue);
    expect(state.isDirty, isFalse);
    expect(state.nextFireAt, DateTime(2026, 3, 10, 12, 30));
    expect(state.showSavedNotice, isTrue);
  });

  test('saving an unchanged screen writes nothing', () async {
    await cubit.load();

    await cubit.save();

    expect(repository.saveCount, 0);
    expect(repository.confirmCount, 0);
  });

  test('a custom window with one time at both ends cannot be saved', () async {
    await cubit.load();
    await cubit.setWindow(DhikrRepeatWindow.custom);
    await cubit.setCustomStart(600);
    await cubit.setCustomEnd(600);

    final state = cubit.state as DhikrRepeatReady;
    expect(state.isDirty, isTrue);
    expect(state.canSave, isFalse);

    await cubit.save();

    expect(repository.saveCount, 0);
  });

  test('interval changes stay on the grid, in the draft', () async {
    await cubit.load();

    await cubit.setInterval(33);

    expect((cubit.state as DhikrRepeatReady).settings.intervalMinutes, 35);

    await cubit.setInterval(5);

    expect((cubit.state as DhikrRepeatReady).settings.intervalMinutes, 15);
    expect(repository.settings.intervalMinutes, 30);
  });

  test('the sound and the window stay in the draft', () async {
    await cubit.load();

    await cubit.selectSound(DhikrRepeatSound.salawatNabi3);
    await cubit.setWindow(DhikrRepeatWindow.custom);
    await cubit.setCustomStart(1320);
    await cubit.setCustomEnd(360);

    final draft = (cubit.state as DhikrRepeatReady).settings;
    expect(draft.sound, DhikrRepeatSound.salawatNabi3);
    expect(draft.window, DhikrRepeatWindow.custom);
    expect(draft.customStartMinute, 1320);
    expect(draft.customEndMinute, 360);
    expect(repository.settings.sound, DhikrRepeatSound.defaultSound);
  });

  test('one tap picks a sound and plays it, a second stops it', () async {
    await cubit.load();

    await cubit.selectSound(DhikrRepeatSound.salawatNabi2);

    var state = cubit.state as DhikrRepeatReady;
    expect(state.settings.sound, DhikrRepeatSound.salawatNabi2);
    expect(state.previewSound, DhikrRepeatSound.salawatNabi2);
    expect(repository.previewCount, 1);

    await cubit.selectSound(DhikrRepeatSound.salawatNabi2);

    state = cubit.state as DhikrRepeatReady;
    expect(state.previewSound, isNull);
    expect(repository.stopPreviewCount, greaterThanOrEqualTo(1));
  });

  test('a preview that fails to start shows the error', () async {
    await cubit.load();
    repository.failPreview = true;

    await cubit.selectSound(DhikrRepeatSound.salawatNabi2);

    final state = cubit.state as DhikrRepeatReady;
    expect(state.previewSound, isNull);
    expect(state.errorMessage, AppStrings.dhikrRepeatPreviewError);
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
    await cubit.setInterval(60);
    repository.failSave = true;

    await cubit.save();

    final state = cubit.state as DhikrRepeatReady;
    expect(repository.settings.intervalMinutes, 30);
    expect(state.savedSettings.intervalMinutes, 30);
    // The draft is kept, so the user can try again
    expect(state.settings.intervalMinutes, 60);
    expect(state.errorMessage, 'save failed');
  });

  test('closing the cubit stops a running preview', () async {
    await cubit.load();
    await cubit.selectSound(DhikrRepeatSound.salawatNabi1);

    await cubit.close();

    expect(repository.stopPreviewCount, greaterThanOrEqualTo(1));
  });

  test('clearError and clearSavedNotice reset their flags', () async {
    await cubit.load();
    await cubit.setEnabled(true);
    await cubit.save();

    cubit
      ..clearSavedNotice()
      ..clearError();

    final state = cubit.state as DhikrRepeatReady;
    expect(state.showSavedNotice, isFalse);
    expect(state.errorMessage, isNull);
  });
}

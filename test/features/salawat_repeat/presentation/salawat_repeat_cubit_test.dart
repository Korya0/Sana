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
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';
import 'package:sana/features/salawat_repeat/domain/repositories/salawat_repeat_repository.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';

class _FakeRepository implements SalawatRepeatRepository {
  SalawatRepeatSettingsEntity settings = const SalawatRepeatSettingsEntity();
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

  @override
  Future<Result<SalawatRepeatSettingsEntity>> load() async {
    if (failLoad) {
      return const FailureResult(UnknownFailure(message: 'load failed'));
    }
    return Success(settings);
  }

  @override
  Future<Result<void>> save(
    SalawatRepeatSettingsEntity value, {
    bool resync = false,
  }) async {
    lastSaveResync = resync;
    saveCount++;
    if (failSave) {
      return const FailureResult(UnknownFailure(message: 'save failed'));
    }
    settings = value;
    return const Success(null);
  }

  @override
  Future<Result<void>> resync() async {
    resyncCount++;
    return save(settings, resync: true);
  }

  @override
  Future<Result<bool>> confirm(
    SalawatRepeatSettingsEntity value,
    String body,
  ) async {
    confirmCount++;
    lastConfirmBody = body;
    return const Success(true);
  }

  @override
  Future<Result<void>> preview(SalawatRepeatSound sound) async {
    if (failPreview) {
      return const FailureResult(
        UnknownFailure(message: AppStrings.salawatRepeatPreviewError),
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
  late SalawatRepeatCubit cubit;

  SalawatRepeatCubit build({List<AppNotification>? reminders}) {
    store = _FakeStore(reminders);
    return SalawatRepeatCubit(
      repository: repository,
      notificationService: NotificationService(
        platform: platform,
        store: store,
        logger: const AppLogger(),
        batteryOptimization: battery,
      ),
    );
  }

  group('SalawatRepeatCubit', () {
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

      final state = cubit.state as SalawatRepeatReady;
      expect(state.settings, const SalawatRepeatSettingsEntity());
      expect(state.savedSettings, const SalawatRepeatSettingsEntity());
      expect(state.isDirty, isFalse);
      expect(state.canSave, isFalse);
      expect(state.needsNotificationPermission, isFalse);
    });

    test('load reports a failure', () async {
      repository.failLoad = true;

      await cubit.load();

      expect(cubit.state, isA<SalawatRepeatFailure>());
    });

    test('an enabled reminder resyncs on load', () async {
      repository.settings = const SalawatRepeatSettingsEntity(isEnabled: true);

      await cubit.load();

      expect(repository.resyncCount, 1);
      expect(cubit.state, isA<SalawatRepeatReady>());
    });

    test('missing notification permission is reported first', () async {
      platform.granted = false;

      await cubit.load();

      final state = cubit.state as SalawatRepeatReady;
      expect(state.needsNotificationPermission, isTrue);
      expect(state.needsExactAlarm, isFalse);
    });

    test('the battery need is reported alongside the notification', () async {
      platform.granted = false;
      battery.ignoring = false;

      await cubit.load();

      final state = cubit.state as SalawatRepeatReady;
      expect(state.needsNotificationPermission, isTrue);
      expect(state.needsBatteryOptimization, isTrue);
    });

    test('a change stays off the repository until it is saved', () async {
      await cubit.load();

      await cubit.setEnabled(true);
      await cubit.setInterval(45);
      await cubit.selectSound(SalawatRepeatSound.salawatNabi3);
      await cubit.setWindow(SalawatRepeatWindow.tenToTen);

      // Nothing saved itself
      expect(repository.settings, const SalawatRepeatSettingsEntity());
      expect(repository.confirmCount, 0);

      final state = cubit.state as SalawatRepeatReady;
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
        AppStrings.salawatRepeatConfirmBody(
          AppStrings.salawatRepeatSoundLabel(4),
          AppStrings.salawatRepeatIntervalEvery(30),
          AppStrings.salawatRepeatWindowAllDay,
        ),
      );

      await cubit.setInterval(45);
      await cubit.setWindow(SalawatRepeatWindow.tenToTen);
      await cubit.save();

      expect(repository.confirmCount, 2);
      expect(
        repository.lastConfirmBody,
        AppStrings.salawatRepeatConfirmBody(
          AppStrings.salawatRepeatSoundLabel(4),
          AppStrings.salawatRepeatIntervalEvery(45),
          AppStrings.salawatRepeatWindowTenToTen,
        ),
      );
    });

    test('a custom window is confirmed with its two times', () async {
      await cubit.load();
      await cubit.setEnabled(true);
      await cubit.setWindow(SalawatRepeatWindow.custom);
      await cubit.setCustomStart(1320);
      await cubit.setCustomEnd(360);
      await cubit.save();

      expect(
        repository.lastConfirmBody,
        AppStrings.salawatRepeatConfirmBody(
          AppStrings.salawatRepeatSoundLabel(4),
          AppStrings.salawatRepeatIntervalEvery(30),
          AppStrings.salawatRepeatCustomSummary('22:00', '06:00'),
        ),
      );
    });

    test('saving keeps the reminder state as set', () async {
      repository.settings = const SalawatRepeatSettingsEntity(isEnabled: true);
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

      final state = cubit.state as SalawatRepeatReady;
      expect(repository.settings.isEnabled, isTrue);
      expect(state.savedSettings.isEnabled, isTrue);
      expect(state.isDirty, isFalse);
      expect(state.showSavedNotice, isTrue);
    });

    test('saving an unchanged screen writes nothing', () async {
      await cubit.load();

      await cubit.save();

      expect(repository.saveCount, 0);
      expect(repository.confirmCount, 0);
    });

    test(
      'a custom window with one time at both ends cannot be saved',
      () async {
        await cubit.load();
        await cubit.setWindow(SalawatRepeatWindow.custom);
        await cubit.setCustomStart(600);
        await cubit.setCustomEnd(600);

        final state = cubit.state as SalawatRepeatReady;
        expect(state.isDirty, isTrue);
        expect(state.canSave, isFalse);

        await cubit.save();

        expect(repository.saveCount, 0);
      },
    );

    test('interval changes stay on the grid, in the draft', () async {
      await cubit.load();

      await cubit.setInterval(33);

      expect((cubit.state as SalawatRepeatReady).settings.intervalMinutes, 35);

      await cubit.setInterval(5);

      expect((cubit.state as SalawatRepeatReady).settings.intervalMinutes, 15);
      expect(repository.settings.intervalMinutes, 30);
    });

    test('the sound and the window stay in the draft', () async {
      await cubit.load();

      await cubit.selectSound(SalawatRepeatSound.salawatNabi3);
      await cubit.setWindow(SalawatRepeatWindow.custom);
      await cubit.setCustomStart(1320);
      await cubit.setCustomEnd(360);

      final draft = (cubit.state as SalawatRepeatReady).settings;
      expect(draft.sound, SalawatRepeatSound.salawatNabi3);
      expect(draft.window, SalawatRepeatWindow.custom);
      expect(draft.customStartMinute, 1320);
      expect(draft.customEndMinute, 360);
      expect(repository.settings.sound, SalawatRepeatSound.defaultSound);
    });

    test('one tap picks a sound and plays it, a second stops it', () async {
      await cubit.load();

      await cubit.selectSound(SalawatRepeatSound.salawatNabi2);

      var state = cubit.state as SalawatRepeatReady;
      expect(state.settings.sound, SalawatRepeatSound.salawatNabi2);
      expect(state.previewSound, SalawatRepeatSound.salawatNabi2);
      expect(repository.previewCount, 1);

      await cubit.selectSound(SalawatRepeatSound.salawatNabi2);

      state = cubit.state as SalawatRepeatReady;
      expect(state.previewSound, isNull);
      expect(repository.stopPreviewCount, greaterThanOrEqualTo(1));
    });

    test('a preview that fails to start shows the error', () async {
      await cubit.load();
      repository.failPreview = true;

      await cubit.selectSound(SalawatRepeatSound.salawatNabi2);

      final state = cubit.state as SalawatRepeatReady;
      expect(state.previewSound, isNull);
      expect(state.errorMessage, AppStrings.salawatRepeatPreviewError);
    });

    test(
      'returning from settings re-reads the permissions and the chain',
      () async {
        platform.granted = false;
        repository.settings = const SalawatRepeatSettingsEntity(
          isEnabled: true,
        );
        await cubit.load();
        expect(
          (cubit.state as SalawatRepeatReady).needsNotificationPermission,
          isTrue,
        );

        platform.granted = true;
        final before = repository.resyncCount;
        cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
        await pumpEventQueue();

        final state = cubit.state as SalawatRepeatReady;
        expect(state.needsNotificationPermission, isFalse);
        expect(repository.resyncCount, greaterThan(before));
      },
    );

    test('granting exact alarms re-arms the chain without moving it', () async {
      platform.exact = false;
      repository.settings = const SalawatRepeatSettingsEntity(isEnabled: true);
      await cubit.load();
      expect((cubit.state as SalawatRepeatReady).needsExactAlarm, isTrue);

      final before = repository.resyncCount;
      await cubit.requestExactAlarms();

      final state = cubit.state as SalawatRepeatReady;
      expect(state.needsExactAlarm, isFalse);
      expect(repository.resyncCount, greaterThan(before));
      // The chain is asked to keep the pending time, so granting the permission
      // makes the alarm exact instead of postponing the reminder
      expect(repository.lastSaveResync, isTrue);
    });

    test('a denied permission request shows the denied card', () async {
      platform
        ..granted = false
        ..requestResult = false;
      await cubit.load();

      await cubit.requestNotificationPermission();

      final state = cubit.state as SalawatRepeatReady;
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
        (cubit.state as SalawatRepeatReady).needsNotificationPermission,
        isFalse,
      );
    });

    test('a save failure keeps the old settings and shows the error', () async {
      await cubit.load();
      await cubit.setInterval(60);
      repository.failSave = true;

      await cubit.save();

      final state = cubit.state as SalawatRepeatReady;
      expect(repository.settings.intervalMinutes, 30);
      expect(state.savedSettings.intervalMinutes, 30);
      // The draft is kept, so the user can try again
      expect(state.settings.intervalMinutes, 60);
      expect(state.errorMessage, 'save failed');
    });

    test('closing the cubit stops a running preview', () async {
      await cubit.load();
      await cubit.selectSound(SalawatRepeatSound.salawatNabi1);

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

      final state = cubit.state as SalawatRepeatReady;
      expect(state.showSavedNotice, isFalse);
      expect(state.errorMessage, isNull);
    });
  });
}

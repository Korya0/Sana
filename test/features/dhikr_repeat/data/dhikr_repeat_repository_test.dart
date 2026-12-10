import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_schedule_request.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source.dart';
import 'package:sana/features/dhikr_repeat/data/repositories/dhikr_repeat_repository_impl.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';

class _FakeLocal implements DhikrRepeatLocalDataSource {
  DhikrRepeatSettingsEntity settings = const DhikrRepeatSettingsEntity();
  bool failLoad = false;
  bool failSave = false;
  final List<DhikrRepeatSettingsEntity> saved = <DhikrRepeatSettingsEntity>[];

  @override
  DhikrRepeatSettingsEntity load() {
    if (failLoad) throw StateError('load failed');
    return settings;
  }

  @override
  Future<void> save(DhikrRepeatSettingsEntity value) async {
    if (failSave) throw StateError('save failed');
    saved.add(value);
    settings = value;
  }
}

class _FakeScheduler implements DhikrRepeatSchedulerDataSource {
  DhikrRepeatScheduleRequest? lastRequest;
  DateTime? next;
  bool failSync = false;
  bool failPreview = false;
  bool previewPlays = true;
  bool failConfirm = false;
  bool confirmShown = true;
  int cancelCount = 0;
  int previewCount = 0;
  int stopPreviewCount = 0;
  int confirmCount = 0;
  DhikrRepeatScheduleRequest? lastConfirmRequest;
  String? lastPreviewKey;

  @override
  Future<DateTime?> sync(DhikrRepeatScheduleRequest request) async {
    if (failSync) throw StateError('sync failed');
    lastRequest = request;
    return next;
  }

  @override
  Future<void> cancel() async => cancelCount++;

  @override
  Future<bool> confirm(DhikrRepeatScheduleRequest request) async {
    if (failConfirm) throw StateError('confirm failed');
    confirmCount++;
    lastConfirmRequest = request;
    return confirmShown;
  }

  @override
  Future<bool> preview(String soundKey) async {
    if (failPreview) throw StateError('preview failed');
    previewCount++;
    lastPreviewKey = soundKey;
    return previewPlays;
  }

  @override
  Future<void> stopPreview() async => stopPreviewCount++;
}

void main() {
  late _FakeLocal local;
  late _FakeScheduler scheduler;
  late DhikrRepeatRepositoryImpl repository;

  setUp(() {
    local = _FakeLocal();
    scheduler = _FakeScheduler();
    repository = DhikrRepeatRepositoryImpl(local, scheduler, const AppLogger());
  });

  test('load returns the stored settings', () async {
    local.settings = const DhikrRepeatSettingsEntity(isEnabled: true);

    final result = await repository.load();

    expect(result, isA<Success<DhikrRepeatSettingsEntity>>());
    expect(
      (result as Success<DhikrRepeatSettingsEntity>).data.isEnabled,
      isTrue,
    );
  });

  test('load reports a failure when the store throws', () async {
    local.failLoad = true;

    final result = await repository.load();

    expect(result, isA<FailureResult<DhikrRepeatSettingsEntity>>());
    expect(
      (result as FailureResult<DhikrRepeatSettingsEntity>).failure.message,
      AppStrings.dhikrRepeatLoadError,
    );
  });

  test('saving a disabled reminder cancels the chain', () async {
    final result = await repository.save(const DhikrRepeatSettingsEntity());

    expect(result, isA<Success<DateTime?>>());
    expect((result as Success<DateTime?>).data, isNull);
    expect(scheduler.cancelCount, 1);
    expect(scheduler.lastRequest, isNull);
    expect(local.saved.single.isEnabled, isFalse);
  });

  test('saving an enabled reminder syncs the chain with its channel', () async {
    scheduler.next = DateTime(2026, 3, 10, 12, 30);
    const settings = DhikrRepeatSettingsEntity(
      isEnabled: true,
      sound: DhikrRepeatSound.salawatNabi2,
    );

    final result = await repository.save(settings);

    expect((result as Success<DateTime?>).data, DateTime(2026, 3, 10, 12, 30));
    final request = scheduler.lastRequest!;
    expect(
      request.channelId,
      DhikrRepeatConstants.channelIdFor('salawat_nabi_2'),
    );
    expect(request.title, AppStrings.dhikrRepeatNotificationTitle);
    expect(request.notificationId, DhikrRepeatConstants.notificationId);
    expect(request.settings, settings);
    expect(request.resync, isFalse);
  });

  test('a failed sync surfaces the save error', () async {
    scheduler.failSync = true;

    final result = await repository.save(
      const DhikrRepeatSettingsEntity(isEnabled: true),
    );

    expect(result, isA<FailureResult<DateTime?>>());
    expect(
      (result as FailureResult<DateTime?>).failure.message,
      AppStrings.dhikrRepeatSaveError,
    );
  });

  test('resync asks the chain to keep a pending alarm', () async {
    local.settings = const DhikrRepeatSettingsEntity(isEnabled: true);
    scheduler.next = DateTime(2026, 3, 10, 13);

    final result = await repository.resync();

    expect((result as Success<DateTime?>).data, DateTime(2026, 3, 10, 13));
    expect(scheduler.lastRequest, isNotNull);
    // A resync must not move a reminder that is still coming
    expect(scheduler.lastRequest!.resync, isTrue);
    expect(
      scheduler.lastRequest!.toMap()[DhikrRepeatConstants.payloadResync],
      isTrue,
    );
  });

  test('preview and stop reach the native chain', () async {
    expect(
      await repository.preview(DhikrRepeatSound.salawatNabi1),
      isA<Success<void>>(),
    );
    expect(scheduler.lastPreviewKey, 'salawat_nabi_1');

    await repository.stopPreview();
    expect(scheduler.stopPreviewCount, 1);
  });

  test('a failed preview reports the preview error', () async {
    scheduler.failPreview = true;

    final result = await repository.preview(DhikrRepeatSound.salawatNabi1);

    expect(result, isA<FailureResult<void>>());
    expect(
      (result as FailureResult<void>).failure.message,
      AppStrings.dhikrRepeatPreviewError,
    );
  });

  test('a missing sound file reports the preview error', () async {
    scheduler.previewPlays = false;

    final result = await repository.preview(DhikrRepeatSound.salawatNabi1);

    expect(result, isA<FailureResult<void>>());
    expect(
      (result as FailureResult<void>).failure.message,
      AppStrings.dhikrRepeatPreviewError,
    );
  });

  test('the confirmation goes out on the chosen sound channel', () async {
    const settings = DhikrRepeatSettingsEntity(
      isEnabled: true,
      sound: DhikrRepeatSound.salawatNabi3,
    );

    final result = await repository.confirm(settings, 'summary');

    expect((result as Success<bool>).data, isTrue);
    final request = scheduler.lastConfirmRequest!;
    expect(request.title, AppStrings.dhikrRepeatConfirmTitle);
    expect(request.body, 'summary');
    expect(
      request.channelId,
      DhikrRepeatConstants.channelIdFor('salawat_nabi_3'),
    );
    expect(request.settings, settings);
  });

  test('a hidden confirmation is reported without an error', () async {
    scheduler.confirmShown = false;

    final result = await repository.confirm(
      const DhikrRepeatSettingsEntity(isEnabled: true),
      'summary',
    );

    expect((result as Success<bool>).data, isFalse);
  });

  test('a failed confirmation reports the save error', () async {
    scheduler.failConfirm = true;

    final result = await repository.confirm(
      const DhikrRepeatSettingsEntity(isEnabled: true),
      'summary',
    );

    expect(result, isA<FailureResult<bool>>());
    expect(
      (result as FailureResult<bool>).failure.message,
      AppStrings.dhikrRepeatSaveError,
    );
  });

  test('stopPreview swallows a native failure', () async {
    final failing = _FailingStopScheduler();

    await DhikrRepeatRepositoryImpl(
      local,
      failing,
      const AppLogger(),
    ).stopPreview();
  });
}

class _FailingStopScheduler extends _FakeScheduler {
  @override
  Future<void> stopPreview() async => throw StateError('stop failed');
}

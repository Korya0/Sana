import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_schedule_request.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source.dart';
import 'package:sana/features/salawat_repeat/data/repositories/salawat_repeat_repository_impl.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';

class _FakeLocal implements SalawatRepeatLocalDataSource {
  SalawatRepeatSettingsEntity settings = const SalawatRepeatSettingsEntity();
  bool failLoad = false;
  bool failSave = false;
  final List<SalawatRepeatSettingsEntity> saved =
      <SalawatRepeatSettingsEntity>[];

  @override
  SalawatRepeatSettingsEntity load() {
    if (failLoad) throw StateError('load failed');
    return settings;
  }

  @override
  Future<void> save(SalawatRepeatSettingsEntity value) async {
    if (failSave) throw StateError('save failed');
    saved.add(value);
    settings = value;
  }
}

class _FakeScheduler implements SalawatRepeatSchedulerDataSource {
  SalawatRepeatScheduleRequest? lastRequest;
  bool failSync = false;
  bool failPreview = false;
  bool previewPlays = true;
  bool failConfirm = false;
  bool confirmShown = true;
  int cancelCount = 0;
  int previewCount = 0;
  int stopPreviewCount = 0;
  int confirmCount = 0;
  SalawatRepeatScheduleRequest? lastConfirmRequest;
  String? lastPreviewKey;

  @override
  Future<void> sync(SalawatRepeatScheduleRequest request) async {
    if (failSync) throw StateError('sync failed');
    lastRequest = request;
  }

  @override
  Future<void> cancel() async => cancelCount++;

  @override
  Future<bool> confirm(SalawatRepeatScheduleRequest request) async {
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
  late SalawatRepeatRepositoryImpl repository;

  group('SalawatRepeatRepository', () {
    setUp(() {
      local = _FakeLocal();
      scheduler = _FakeScheduler();
      repository = SalawatRepeatRepositoryImpl(
        local,
        scheduler,
        const AppLogger(),
      );
    });

    test('load returns the stored settings', () async {
      local.settings = const SalawatRepeatSettingsEntity(isEnabled: true);

      final result = await repository.load();

      expect(result, isA<Success<SalawatRepeatSettingsEntity>>());
      expect(
        (result as Success<SalawatRepeatSettingsEntity>).data.isEnabled,
        isTrue,
      );
    });

    test('load reports a failure when the store throws', () async {
      local.failLoad = true;

      final result = await repository.load();

      expect(result, isA<FailureResult<SalawatRepeatSettingsEntity>>());
      expect(
        (result as FailureResult<SalawatRepeatSettingsEntity>).failure.message,
        AppStrings.salawatRepeatLoadError,
      );
    });

    test('saving a disabled reminder cancels the chain', () async {
      final result = await repository.save(const SalawatRepeatSettingsEntity());

      expect(result, isA<Success<void>>());
      expect(scheduler.cancelCount, 1);
      expect(scheduler.lastRequest, isNull);
      expect(local.saved.single.isEnabled, isFalse);
    });

    test(
      'saving an enabled reminder syncs the chain with its channel',
      () async {
        const settings = SalawatRepeatSettingsEntity(
          isEnabled: true,
          sound: SalawatRepeatSound.salawatNabi2,
        );

        final result = await repository.save(settings);

        expect(result, isA<Success<void>>());
        final request = scheduler.lastRequest!;
        expect(
          request.channelId,
          SalawatRepeatConstants.channelIdFor('salawat_nabi_2'),
        );
        expect(request.title, AppStrings.salawatRepeatTitle);
        expect(request.settings, settings);
        expect(request.resync, isFalse);
      },
    );

    test('a failed sync surfaces the save error', () async {
      scheduler.failSync = true;

      final result = await repository.save(
        const SalawatRepeatSettingsEntity(isEnabled: true),
      );

      expect(result, isA<FailureResult<void>>());
      expect(
        (result as FailureResult<void>).failure.message,
        AppStrings.azkarReminderSaveError,
      );
      // The previous settings are restored so local and native stay paired.
      expect(local.settings, const SalawatRepeatSettingsEntity());
    });

    test('resync asks the chain to keep a pending alarm', () async {
      local.settings = const SalawatRepeatSettingsEntity(isEnabled: true);

      final result = await repository.resync();

      expect(result, isA<Success<void>>());
      expect(scheduler.lastRequest, isNotNull);
      // A resync must not move a reminder that is still coming
      expect(scheduler.lastRequest!.resync, isTrue);
      expect(
        scheduler.lastRequest!.toMap()[SalawatRepeatConstants.payloadResync],
        isTrue,
      );
    });

    test('preview and stop reach the native chain', () async {
      expect(
        await repository.preview(SalawatRepeatSound.salawatNabi1),
        isA<Success<void>>(),
      );
      expect(scheduler.lastPreviewKey, 'salawat_nabi_1');

      await repository.stopPreview();
      expect(scheduler.stopPreviewCount, 1);
    });

    test('a failed preview reports the preview error', () async {
      scheduler.failPreview = true;

      final result = await repository.preview(SalawatRepeatSound.salawatNabi1);

      expect(result, isA<FailureResult<void>>());
      expect(
        (result as FailureResult<void>).failure.message,
        AppStrings.salawatRepeatPreviewError,
      );
    });

    test('a missing sound file reports the preview error', () async {
      scheduler.previewPlays = false;

      final result = await repository.preview(SalawatRepeatSound.salawatNabi1);

      expect(result, isA<FailureResult<void>>());
      expect(
        (result as FailureResult<void>).failure.message,
        AppStrings.salawatRepeatPreviewError,
      );
    });

    test('the confirmation goes out on the chosen sound channel', () async {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        sound: SalawatRepeatSound.salawatNabi3,
      );

      final result = await repository.confirm(settings, 'summary');

      expect((result as Success<bool>).data, isTrue);
      final request = scheduler.lastConfirmRequest!;
      expect(request.title, AppStrings.salawatRepeatConfirmTitle);
      expect(request.body, 'summary');
      expect(
        request.channelId,
        SalawatRepeatConstants.channelIdFor('salawat_nabi_3'),
      );
      expect(request.settings, settings);
    });

    test('a hidden confirmation is reported without an error', () async {
      scheduler.confirmShown = false;

      final result = await repository.confirm(
        const SalawatRepeatSettingsEntity(isEnabled: true),
        'summary',
      );

      expect((result as Success<bool>).data, isFalse);
    });

    test('a failed confirmation reports the confirm error', () async {
      scheduler.failConfirm = true;

      final result = await repository.confirm(
        const SalawatRepeatSettingsEntity(isEnabled: true),
        'summary',
      );

      expect(result, isA<FailureResult<bool>>());
      expect(
        (result as FailureResult<bool>).failure.message,
        AppStrings.salawatRepeatConfirmError,
      );
    });

    test('stopPreview swallows a native failure', () async {
      final failing = _FailingStopScheduler();

      await SalawatRepeatRepositoryImpl(
        local,
        failing,
        const AppLogger(),
      ).stopPreview();
    });
  });
}

class _FailingStopScheduler extends _FakeScheduler {
  @override
  Future<void> stopPreview() async => throw StateError('stop failed');
}

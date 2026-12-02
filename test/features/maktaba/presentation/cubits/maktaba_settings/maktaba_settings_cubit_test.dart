import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_cache_size_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaSettingsCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository();
    cubit = MaktabaSettingsCubit(
      GetMaktabaSettingsUseCase(repository),
      UpdateMaktabaSettingsUseCase(repository),
      GetMaktabaCacheSizeUseCase(repository),
      ClearMaktabaCacheUseCase(repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('starts in the loading state', () {
    expect(cubit.state, isA<MaktabaSettingsLoading>());
  });

  test('load emits the settings and the cache size', () async {
    repository
      ..settings = const MaktabaSettingsEntity(
        useJsDelivr: true,
        hideShia: true,
      )
      ..cacheSize = 4.5;

    await cubit.load();

    final loaded = cubit.state as MaktabaSettingsLoaded;
    expect(loaded.settings.useJsDelivr, isTrue);
    expect(loaded.settings.hideShia, isTrue);
    expect(loaded.cacheMegabytes, 4.5);
    expect(loaded.isBusy, isFalse);
  });

  test('load falls back to zero when the size fails', () async {
    repository.cacheSize = 9;
    repository.cacheSizeFails = true;

    await cubit.load();

    final loaded = cubit.state as MaktabaSettingsLoaded;
    expect(loaded.cacheMegabytes, 0);
  });

  test('load emits the error message on failure', () async {
    repository.failure = const CacheFailure(message: 'offline');

    await cubit.load();

    expect(cubit.state, isA<MaktabaSettingsError>());
    expect((cubit.state as MaktabaSettingsError).message, 'offline');
  });

  test('setHideShia persists the new value', () async {
    await cubit.load();

    final saved = await cubit.setHideShia(true);

    expect(saved, isTrue);
    expect((cubit.state as MaktabaSettingsLoaded).settings.hideShia, isTrue);
    expect(repository.settings.hideShia, isTrue);
  });

  test('setUseJsDelivr reverts when the write fails', () async {
    await cubit.load();
    repository.settingsWriteFails = true;

    final saved = await cubit.setUseJsDelivr(true);

    final loaded = cubit.state as MaktabaSettingsLoaded;
    expect(saved, isFalse);
    expect(loaded.settings.useJsDelivr, isFalse);
    expect(loaded.isBusy, isFalse);
  });

  test('the busy guard rejects a second toggle', () async {
    await cubit.load();
    repository.settingsWriteFails = true;

    final first = cubit.setHideShia(true);
    final second = cubit.setUseJsDelivr(true);

    expect(await second, isFalse);
    expect(await first, isFalse);
  });

  test('a toggle before the load is ignored', () async {
    expect(await cubit.setHideShia(true), isFalse);
    expect(cubit.state, isA<MaktabaSettingsLoading>());
  });

  test('clearCache resets the size to zero', () async {
    repository.cacheSize = 8;
    await cubit.load();

    final cleared = await cubit.clearCache();

    expect(cleared, isTrue);
    expect((cubit.state as MaktabaSettingsLoaded).cacheMegabytes, 0);
  });

  test('clearCache keeps the size when the clear fails', () async {
    repository.cacheSize = 8;
    await cubit.load();
    repository.clearCacheFails = true;

    final cleared = await cubit.clearCache();

    expect(cleared, isFalse);
    expect((cubit.state as MaktabaSettingsLoaded).cacheMegabytes, 8);
    expect((cubit.state as MaktabaSettingsLoaded).isBusy, isFalse);
  });

  test('clearCache before the load is ignored', () async {
    expect(await cubit.clearCache(), isFalse);
    expect(cubit.state, isA<MaktabaSettingsLoading>());
  });
}

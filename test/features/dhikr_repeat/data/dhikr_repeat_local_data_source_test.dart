import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source_impl.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';

class _FakeStore implements AppKeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  late _FakeStore store;
  late DhikrRepeatLocalDataSourceImpl dataSource;

  setUp(() {
    store = _FakeStore();
    dataSource = DhikrRepeatLocalDataSourceImpl(store, const AppLogger());
  });

  test('returns the defaults when nothing is stored', () {
    expect(dataSource.load(), const DhikrRepeatSettingsEntity());
  });

  test('round trips every field', () async {
    const settings = DhikrRepeatSettingsEntity(
      isEnabled: true,
      sound: DhikrRepeatSound.salawatNabi3,
      intervalMinutes: 45,
      window: DhikrRepeatWindow.custom,
      customStartMinute: 1320,
      customEndMinute: 360,
    );

    await dataSource.save(settings);

    expect(dataSource.load(), settings);
  });

  test('falls back to the defaults on corrupt json', () async {
    store.values[AppStorageKeys.dhikrRepeatSettings] = '{not json';

    expect(dataSource.load(), const DhikrRepeatSettingsEntity());
  });

  test('ignores unknown values and out of range minutes', () async {
    store.values[AppStorageKeys.dhikrRepeatSettings] = jsonEncode(
      <String, Object>{
        DhikrRepeatConstants.dhikrRepeatEnabledKey: true,
        DhikrRepeatConstants.dhikrRepeatSoundKey: 'unknown',
        DhikrRepeatConstants.dhikrRepeatIntervalMinutesKey: 500,
        DhikrRepeatConstants.dhikrRepeatWindowKey: 'unknown',
        DhikrRepeatConstants.dhikrRepeatCustomStartMinuteKey: 5000,
        DhikrRepeatConstants.dhikrRepeatCustomEndMinuteKey: -3,
      },
    );

    final settings = dataSource.load();

    expect(settings.isEnabled, isTrue);
    expect(settings.sound, DhikrRepeatSound.defaultSound);
    expect(settings.intervalMinutes, 120);
    expect(settings.window, DhikrRepeatWindow.allDay);
    expect(
      settings.customStartMinute,
      DhikrRepeatConstants.tenToTenStartMinute,
    );
    expect(settings.customEndMinute, DhikrRepeatConstants.tenToTenEndMinute);
  });

  test('snaps a stored interval onto the step grid', () async {
    store.values[AppStorageKeys.dhikrRepeatSettings] = jsonEncode(
      <String, Object>{
        DhikrRepeatConstants.dhikrRepeatIntervalMinutesKey: 32,
      },
    );

    expect(dataSource.load().intervalMinutes, 30);
  });
}

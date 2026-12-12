import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source_impl.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';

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
  late SalawatRepeatLocalDataSourceImpl dataSource;

  group('SalawatRepeatLocalDataSource', () {
    setUp(() {
      store = _FakeStore();
      dataSource = SalawatRepeatLocalDataSourceImpl(store, const AppLogger());
    });

    test('returns the defaults when nothing is stored', () {
      expect(dataSource.load(), const SalawatRepeatSettingsEntity());
    });

    test('round trips every field', () async {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        sound: SalawatRepeatSound.salawatNabi3,
        intervalMinutes: 45,
        window: SalawatRepeatWindow.custom,
        customStartMinute: 1320,
        customEndMinute: 360,
      );

      await dataSource.save(settings);

      expect(dataSource.load(), settings);
    });

    test('falls back to the defaults on corrupt json', () async {
      store.values[AppStorageKeys.salawatRepeatSettings] = '{not json';

      expect(dataSource.load(), const SalawatRepeatSettingsEntity());
    });

    test('ignores unknown values and out of range minutes', () async {
      store.values[AppStorageKeys.salawatRepeatSettings] = jsonEncode(
        <String, Object>{
          SalawatRepeatConstants.salawatRepeatEnabledKey: true,
          SalawatRepeatConstants.salawatRepeatSoundKey: 'unknown',
          SalawatRepeatConstants.salawatRepeatIntervalMinutesKey: 500,
          SalawatRepeatConstants.salawatRepeatWindowKey: 'unknown',
          SalawatRepeatConstants.salawatRepeatCustomStartMinuteKey: 5000,
          SalawatRepeatConstants.salawatRepeatCustomEndMinuteKey: -3,
        },
      );

      final settings = dataSource.load();

      expect(settings.isEnabled, isTrue);
      expect(settings.sound, SalawatRepeatSound.defaultSound);
      expect(settings.intervalMinutes, 120);
      expect(settings.window, SalawatRepeatWindow.allDay);
      expect(
        settings.customStartMinute,
        SalawatRepeatConstants.customDefaultStartMinute,
      );
      expect(
        settings.customEndMinute,
        SalawatRepeatConstants.customDefaultEndMinute,
      );
    });

    test('snaps a stored interval onto the step grid', () async {
      store.values[AppStorageKeys.salawatRepeatSettings] = jsonEncode(
        <String, Object>{
          SalawatRepeatConstants.salawatRepeatIntervalMinutesKey: 32,
        },
      );

      expect(dataSource.load().intervalMinutes, 30);
    });
  });
}

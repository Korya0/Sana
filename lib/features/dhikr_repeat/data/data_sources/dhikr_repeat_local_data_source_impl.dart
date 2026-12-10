import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';

/// Local settings storage over the key-value store.
class DhikrRepeatLocalDataSourceImpl implements DhikrRepeatLocalDataSource {
  // Creates data source
  const DhikrRepeatLocalDataSourceImpl(this._store, this._logger);

  final AppKeyValueStore _store;
  final AppLogger _logger;

  // Load
  @override
  DhikrRepeatSettingsEntity load() {
    final raw = _store.read<String>(AppStorageKeys.dhikrRepeatSettings);
    if (raw == null || raw.isEmpty) return const DhikrRepeatSettingsEntity();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected settings shape');
      }
      return _fromJson(decoded);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'DhikrRepeatLocalDataSource: load failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const DhikrRepeatSettingsEntity();
    }
  }

  // Save
  @override
  Future<void> save(DhikrRepeatSettingsEntity settings) => _store.write(
    AppStorageKeys.dhikrRepeatSettings,
    jsonEncode(<String, Object>{
      DhikrRepeatConstants.dhikrRepeatVersionKey:
          DhikrRepeatConstants.currentDhikrRepeatSchemaVersion,
      DhikrRepeatConstants.dhikrRepeatEnabledKey: settings.isEnabled,
      DhikrRepeatConstants.dhikrRepeatSoundKey: settings.sound.key,
      DhikrRepeatConstants.dhikrRepeatIntervalMinutesKey:
          settings.intervalMinutes,
      DhikrRepeatConstants.dhikrRepeatWindowKey: settings.window.key,
      DhikrRepeatConstants.dhikrRepeatCustomStartMinuteKey:
          settings.customStartMinute,
      DhikrRepeatConstants.dhikrRepeatCustomEndMinuteKey:
          settings.customEndMinute,
    }),
  );

  // Maps stored json, ignoring unknown or out-of-range values
  static DhikrRepeatSettingsEntity _fromJson(Map<String, dynamic> json) {
    final version = json[DhikrRepeatConstants.dhikrRepeatVersionKey];
    if (version is int &&
        version > DhikrRepeatConstants.currentDhikrRepeatSchemaVersion) {
      throw const FormatException('Unsupported settings schema version');
    }
    final soundKey = json[DhikrRepeatConstants.dhikrRepeatSoundKey];
    final windowKey = json[DhikrRepeatConstants.dhikrRepeatWindowKey];
    final interval = json[DhikrRepeatConstants.dhikrRepeatIntervalMinutesKey];
    return DhikrRepeatSettingsEntity(
      isEnabled: json[DhikrRepeatConstants.dhikrRepeatEnabledKey] == true,
      sound: soundKey is String
          ? DhikrRepeatSound.fromKey(soundKey) ?? DhikrRepeatSound.defaultSound
          : DhikrRepeatSound.defaultSound,
      intervalMinutes: interval is int
          ? DhikrRepeatConstants.clampInterval(interval)
          : DhikrRepeatConstants.defaultIntervalMinutes,
      window: windowKey is String
          ? DhikrRepeatWindow.fromKey(windowKey) ?? DhikrRepeatWindow.allDay
          : DhikrRepeatWindow.allDay,
      customStartMinute: _minuteOfDay(
        json[DhikrRepeatConstants.dhikrRepeatCustomStartMinuteKey],
        DhikrRepeatConstants.tenToTenStartMinute,
      ),
      customEndMinute: _minuteOfDay(
        json[DhikrRepeatConstants.dhikrRepeatCustomEndMinuteKey],
        DhikrRepeatConstants.tenToTenEndMinute,
      ),
    );
  }

  // Reads a minute of day, rejecting values outside one day
  static int _minuteOfDay(Object? value, int fallback) {
    if (value is! int) return fallback;
    if (value < 0 || value >= Duration.minutesPerDay) return fallback;
    return value;
  }
}

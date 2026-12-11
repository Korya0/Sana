import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';

/// Local settings storage over the key-value store.
class SalawatRepeatLocalDataSourceImpl implements SalawatRepeatLocalDataSource {
  // Creates data source
  const SalawatRepeatLocalDataSourceImpl(this._store, this._logger);

  final AppKeyValueStore _store;
  final AppLogger _logger;

  // Load
  @override
  SalawatRepeatSettingsEntity load() {
    final raw = _store.read<String>(AppStorageKeys.salawatRepeatSettings);
    if (raw == null || raw.isEmpty) return const SalawatRepeatSettingsEntity();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected settings shape');
      }
      return _fromJson(decoded);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'SalawatRepeatLocalDataSource: load failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const SalawatRepeatSettingsEntity();
    }
  }

  // Save
  @override
  Future<void> save(SalawatRepeatSettingsEntity settings) => _store.write(
    AppStorageKeys.salawatRepeatSettings,
    jsonEncode(<String, Object>{
      SalawatRepeatConstants.salawatRepeatVersionKey:
          SalawatRepeatConstants.currentSalawatRepeatSchemaVersion,
      SalawatRepeatConstants.salawatRepeatEnabledKey: settings.isEnabled,
      SalawatRepeatConstants.salawatRepeatSoundKey: settings.sound.key,
      SalawatRepeatConstants.salawatRepeatIntervalMinutesKey:
          settings.intervalMinutes,
      SalawatRepeatConstants.salawatRepeatWindowKey: settings.window.key,
      SalawatRepeatConstants.salawatRepeatCustomStartMinuteKey:
          settings.customStartMinute,
      SalawatRepeatConstants.salawatRepeatCustomEndMinuteKey:
          settings.customEndMinute,
    }),
  );

  // Maps stored json, ignoring unknown or out-of-range values
  static SalawatRepeatSettingsEntity _fromJson(Map<String, dynamic> json) {
    final version = json[SalawatRepeatConstants.salawatRepeatVersionKey];
    if (version is int &&
        version > SalawatRepeatConstants.currentSalawatRepeatSchemaVersion) {
      throw const FormatException('Unsupported settings schema version');
    }
    final soundKey = json[SalawatRepeatConstants.salawatRepeatSoundKey];
    final windowKey = json[SalawatRepeatConstants.salawatRepeatWindowKey];
    final interval =
        json[SalawatRepeatConstants.salawatRepeatIntervalMinutesKey];
    return SalawatRepeatSettingsEntity(
      isEnabled: json[SalawatRepeatConstants.salawatRepeatEnabledKey] == true,
      sound: soundKey is String
          ? SalawatRepeatSound.fromKey(soundKey) ??
                SalawatRepeatSound.defaultSound
          : SalawatRepeatSound.defaultSound,
      intervalMinutes: interval is int
          ? SalawatRepeatConstants.clampInterval(interval)
          : SalawatRepeatConstants.defaultIntervalMinutes,
      window: windowKey is String
          ? SalawatRepeatWindow.fromKey(windowKey) ?? SalawatRepeatWindow.allDay
          : SalawatRepeatWindow.allDay,
      customStartMinute: _minuteOfDay(
        json[SalawatRepeatConstants.salawatRepeatCustomStartMinuteKey],
        SalawatRepeatConstants.customDefaultStartMinute,
      ),
      customEndMinute: _minuteOfDay(
        json[SalawatRepeatConstants.salawatRepeatCustomEndMinuteKey],
        SalawatRepeatConstants.customDefaultEndMinute,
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

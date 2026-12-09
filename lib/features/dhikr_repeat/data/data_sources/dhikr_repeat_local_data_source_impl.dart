import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';

class DhikrRepeatLocalDataSourceImpl implements DhikrRepeatLocalDataSource {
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
      DhikrRepeatConstants.keyVersion: DhikrRepeatConstants.schemaVersion,
      DhikrRepeatConstants.keyEnabled: settings.isEnabled,
      DhikrRepeatConstants.keySound: settings.sound.key,
      DhikrRepeatConstants.keyIntervalMinutes: settings.intervalMinutes,
      DhikrRepeatConstants.keyWindow: settings.window.key,
      DhikrRepeatConstants.keyCustomStartMinute: settings.customStartMinute,
      DhikrRepeatConstants.keyCustomEndMinute: settings.customEndMinute,
    }),
  );

  // Maps stored json, ignoring unknown or out-of-range values
  static DhikrRepeatSettingsEntity _fromJson(Map<String, dynamic> json) {
    final soundKey = json[DhikrRepeatConstants.keySound];
    final windowKey = json[DhikrRepeatConstants.keyWindow];
    final interval = json[DhikrRepeatConstants.keyIntervalMinutes];
    return DhikrRepeatSettingsEntity(
      isEnabled: json[DhikrRepeatConstants.keyEnabled] == true,
      sound: soundKey is String
          ? DhikrRepeatSound.fromKey(soundKey) ?? DhikrRepeatSound.salawatNabi1
          : DhikrRepeatSound.salawatNabi1,
      intervalMinutes: interval is int
          ? DhikrRepeatConstants.clampInterval(interval)
          : DhikrRepeatConstants.defaultIntervalMinutes,
      window: windowKey is String
          ? DhikrRepeatWindow.fromKey(windowKey) ?? DhikrRepeatWindow.allDay
          : DhikrRepeatWindow.allDay,
      customStartMinute: _minuteOfDay(
        json[DhikrRepeatConstants.keyCustomStartMinute],
        DhikrRepeatConstants.tenToTenStartMinute,
      ),
      customEndMinute: _minuteOfDay(
        json[DhikrRepeatConstants.keyCustomEndMinute],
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

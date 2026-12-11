import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';

/// Feature constants for storage, channels and interval bounds.
abstract final class SalawatRepeatConstants {
  static const String owner = 'salawat_repeat';
  static const String notificationPayload = '$owner:open';

  // Interval bounds, in minutes
  static const int intervalMinMinutes =
      SalawatRepeatSettingsEntity.intervalMinMinutes;
  static const int intervalMaxMinutes =
      SalawatRepeatSettingsEntity.intervalMaxMinutes;
  static const int intervalStepMinutes =
      SalawatRepeatSettingsEntity.intervalStepMinutes;
  static const int defaultIntervalMinutes =
      SalawatRepeatSettingsEntity.defaultIntervalMinutes;

  // The 10:00 to 22:00 window
  static const int tenToTenStartMinute =
      SalawatRepeatSettingsEntity.tenToTenStartMinute;
  static const int tenToTenEndMinute =
      SalawatRepeatSettingsEntity.tenToTenEndMinute;

  // Default custom window, 08:00 to 23:00
  static const int customDefaultStartMinute =
      SalawatRepeatSettingsEntity.customDefaultStartMinute;
  static const int customDefaultEndMinute =
      SalawatRepeatSettingsEntity.customDefaultEndMinute;

  // Native channel
  static const String methodChannel = 'sana/salawat_repeat';
  static const String methodSync = 'sync';
  static const String methodCancel = 'cancel';
  static const String methodConfirm = 'confirm';
  static const String methodPreview = 'preview';
  static const String methodStopPreview = 'stopPreview';

  // One channel per sound; the version makes a replaced file a new channel
  static const String channelIdPrefix = 'salawat_repeat_';
  static const int channelVersion = 1;

  // Persisted JSON keys (snake_case)
  static const int currentSalawatRepeatSchemaVersion = 1;
  static const String salawatRepeatVersionKey = 'version';
  static const String salawatRepeatEnabledKey = 'enabled';
  static const String salawatRepeatSoundKey = 'sound';
  static const String salawatRepeatIntervalMinutesKey = 'interval_minutes';
  static const String salawatRepeatWindowKey = 'window';
  static const String salawatRepeatCustomStartMinuteKey = 'custom_start_minute';
  static const String salawatRepeatCustomEndMinuteKey = 'custom_end_minute';

  // Native payload keys
  static const String payloadEnabled = 'enabled';
  static const String payloadSound = 'sound';
  static const String payloadIntervalMinutes = 'interval_minutes';
  static const String payloadWindowStartMinute = 'window_start_minute';
  static const String payloadWindowEndMinute = 'window_end_minute';
  static const String payloadChannelId = 'channel_id';
  static const String payloadChannelName = 'channel_name';
  static const String payloadTitle = 'title';
  static const String payloadBody = 'body';
  static const String payloadResync = 'resync';

  // Channel id for a sound key
  static String channelIdFor(String soundKey) =>
      '$channelIdPrefix${soundKey}_v$channelVersion';

  // Keeps an interval inside the allowed range and on the step grid
  static int clampInterval(int minutes) {
    if (minutes <= intervalMinMinutes) return intervalMinMinutes;
    if (minutes >= intervalMaxMinutes) return intervalMaxMinutes;
    final stepped =
        (minutes / intervalStepMinutes).round() * intervalStepMinutes;
    return stepped.clamp(intervalMinMinutes, intervalMaxMinutes);
  }
}

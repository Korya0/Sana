import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';

/// Feature constants for storage, channels and interval bounds.
abstract final class DhikrRepeatConstants {
  static const String owner = 'dhikr_repeat';
  static const String notificationId = 'dhikr_repeat_salawat';
  static const String notificationPayload = '$owner:open';

  // Interval bounds, in minutes
  static const int intervalMinMinutes = 15;
  static const int intervalMaxMinutes = 120;
  static const int intervalStepMinutes = 5;
  static const int defaultIntervalMinutes =
      DhikrRepeatSettingsEntity.defaultIntervalMinutes;

  // The 10:00 to 22:00 window
  static const int tenToTenStartMinute =
      DhikrRepeatSettingsEntity.tenToTenStartMinute;
  static const int tenToTenEndMinute =
      DhikrRepeatSettingsEntity.tenToTenEndMinute;

  // Default custom window, 08:00 to 23:00
  static const int customDefaultStartMinute = 8 * Duration.minutesPerHour;
  static const int customDefaultEndMinute = 23 * Duration.minutesPerHour;

  // Native channel
  static const String methodChannel = 'sana/dhikr_repeat';
  static const String methodSync = 'sync';
  static const String methodCancel = 'cancel';
  static const String methodConfirm = 'confirm';
  static const String methodPreview = 'preview';
  static const String methodStopPreview = 'stopPreview';

  // One channel per sound; the version makes a replaced file a new channel
  static const String channelIdPrefix = 'dhikr_repeat_';
  static const int channelVersion = 1;

  // Persisted JSON keys (snake_case)
  static const int currentDhikrRepeatSchemaVersion = 1;
  static const String dhikrRepeatVersionKey = 'version';
  static const String dhikrRepeatEnabledKey = 'enabled';
  static const String dhikrRepeatSoundKey = 'sound';
  static const String dhikrRepeatIntervalMinutesKey = 'interval_minutes';
  static const String dhikrRepeatWindowKey = 'window';
  static const String dhikrRepeatCustomStartMinuteKey = 'custom_start_minute';
  static const String dhikrRepeatCustomEndMinuteKey = 'custom_end_minute';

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
  static const String payloadNotificationId = 'notification_id';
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

import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';

/// One native chain request with its notification copy.
class DhikrRepeatScheduleRequest {
  // Creates request
  const DhikrRepeatScheduleRequest({
    required this.settings,
    required this.title,
    required this.body,
    required this.channelId,
    required this.channelName,
    required this.notificationId,
    this.resync = false,
  });

  final DhikrRepeatSettingsEntity settings;
  final String title;
  final String body;
  final String channelId;
  final String channelName;
  final String notificationId;

  /// True when the settings did not change and the chain should keep a pending
  /// alarm that is still in the future.
  final bool resync;

  // Payload handed to the native chain
  Map<String, Object?> toMap() => <String, Object?>{
    DhikrRepeatConstants.payloadEnabled: settings.isEnabled,
    DhikrRepeatConstants.payloadSound: settings.sound.key,
    DhikrRepeatConstants.payloadIntervalMinutes: settings.intervalMinutes,
    DhikrRepeatConstants.payloadWindowStartMinute: settings.windowStartMinute,
    DhikrRepeatConstants.payloadWindowEndMinute: settings.windowEndMinute,
    DhikrRepeatConstants.payloadChannelId: channelId,
    DhikrRepeatConstants.payloadChannelName: channelName,
    DhikrRepeatConstants.payloadTitle: title,
    DhikrRepeatConstants.payloadBody: body,
    DhikrRepeatConstants.payloadNotificationId: notificationId,
    DhikrRepeatConstants.payloadResync: resync,
  };
}

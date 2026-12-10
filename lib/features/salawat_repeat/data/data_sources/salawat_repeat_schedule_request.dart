import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';

/// One native chain request with its notification copy.
class SalawatRepeatScheduleRequest {
  // Creates request
  const SalawatRepeatScheduleRequest({
    required this.settings,
    required this.title,
    required this.body,
    required this.channelId,
    required this.channelName,
    required this.notificationId,
    this.resync = false,
  });

  final SalawatRepeatSettingsEntity settings;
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
    SalawatRepeatConstants.payloadEnabled: settings.isEnabled,
    SalawatRepeatConstants.payloadSound: settings.sound.key,
    SalawatRepeatConstants.payloadIntervalMinutes: settings.intervalMinutes,
    SalawatRepeatConstants.payloadWindowStartMinute: settings.windowStartMinute,
    SalawatRepeatConstants.payloadWindowEndMinute: settings.windowEndMinute,
    SalawatRepeatConstants.payloadChannelId: channelId,
    SalawatRepeatConstants.payloadChannelName: channelName,
    SalawatRepeatConstants.payloadTitle: title,
    SalawatRepeatConstants.payloadBody: body,
    SalawatRepeatConstants.payloadNotificationId: notificationId,
    SalawatRepeatConstants.payloadResync: resync,
  };
}

import 'package:flutter/foundation.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';

@immutable
sealed class DhikrRepeatState {
  // Creates state
  const DhikrRepeatState();

  // True when the settings are known and the page can be shown
  bool get isReady => this is DhikrRepeatReady;
}

final class DhikrRepeatInitial extends DhikrRepeatState {
  // Creates state
  const DhikrRepeatInitial();
}

final class DhikrRepeatLoading extends DhikrRepeatState {
  // Creates state
  const DhikrRepeatLoading();
}

final class DhikrRepeatReady extends DhikrRepeatState {
  // Creates state
  const DhikrRepeatReady({
    required this.settings,
    required this.usedSlots,
    required this.totalSlots,
    required this.canEnable,
    this.nextFireAt,
    this.needsNotificationPermission = false,
    this.notificationDenied = false,
    this.needsExactAlarm = false,
    this.needsBatteryOptimization = false,
    this.previewSound,
    this.showSavedNotice = false,
    this.errorMessage,
  });

  final DhikrRepeatSettingsEntity settings;
  final int usedSlots;
  final int totalSlots;
  final bool canEnable;
  final DateTime? nextFireAt;
  final bool needsNotificationPermission;
  final bool notificationDenied;
  final bool needsExactAlarm;
  final bool needsBatteryOptimization;
  final DhikrRepeatSound? previewSound;
  final bool showSavedNotice;
  final String? errorMessage;

  // True when any permission is still missing
  bool get hasPermissionGap =>
      needsNotificationPermission ||
      needsExactAlarm ||
      needsBatteryOptimization;

  // Copies state
  DhikrRepeatReady copyWith({
    DhikrRepeatSettingsEntity? settings,
    int? usedSlots,
    int? totalSlots,
    bool? canEnable,
    DateTime? Function()? nextFireAt,
    bool? needsNotificationPermission,
    bool? notificationDenied,
    bool? needsExactAlarm,
    bool? needsBatteryOptimization,
    DhikrRepeatSound? Function()? previewSound,
    bool? showSavedNotice,
    String? Function()? errorMessage,
  }) => DhikrRepeatReady(
    settings: settings ?? this.settings,
    usedSlots: usedSlots ?? this.usedSlots,
    totalSlots: totalSlots ?? this.totalSlots,
    canEnable: canEnable ?? this.canEnable,
    nextFireAt: nextFireAt != null ? nextFireAt() : this.nextFireAt,
    needsNotificationPermission:
        needsNotificationPermission ?? this.needsNotificationPermission,
    notificationDenied: notificationDenied ?? this.notificationDenied,
    needsExactAlarm: needsExactAlarm ?? this.needsExactAlarm,
    needsBatteryOptimization:
        needsBatteryOptimization ?? this.needsBatteryOptimization,
    previewSound: previewSound != null ? previewSound() : this.previewSound,
    showSavedNotice: showSavedNotice ?? this.showSavedNotice,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}

final class DhikrRepeatFailure extends DhikrRepeatState {
  // Creates state
  const DhikrRepeatFailure(this.message);

  final String message;
}

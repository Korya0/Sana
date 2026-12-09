import 'package:flutter/foundation.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_validation.dart';

@immutable
sealed class DhikrRepeatState {
  // Creates state
  const DhikrRepeatState();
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
    required this.savedSettings,
    required this.settings,
    this.nextFireAt,
    this.needsNotificationPermission = false,
    this.notificationDenied = false,
    this.needsExactAlarm = false,
    this.needsBatteryOptimization = false,
    this.previewSound,
    this.showSavedNotice = false,
    this.errorMessage,
  });

  // What the repository holds: the reminder that actually runs
  final DhikrRepeatSettingsEntity savedSettings;

  // What the screen shows and the user edits; only a save stores it
  final DhikrRepeatSettingsEntity settings;

  final DateTime? nextFireAt;
  final bool needsNotificationPermission;
  final bool notificationDenied;
  final bool needsExactAlarm;
  final bool needsBatteryOptimization;
  final DhikrRepeatSound? previewSound;
  final bool showSavedNotice;
  final String? errorMessage;

  // True when the screen holds changes the repository does not have
  bool get isDirty => settings != savedSettings;

  // The save action is offered only for a changed screen that is valid
  bool get canSave => isDirty && DhikrRepeatValidation.isValid(settings);

  // True when any permission is still missing
  bool get hasPermissionGap =>
      needsNotificationPermission ||
      needsExactAlarm ||
      needsBatteryOptimization;

  // Copies state
  DhikrRepeatReady copyWith({
    DhikrRepeatSettingsEntity? savedSettings,
    DhikrRepeatSettingsEntity? settings,
    DateTime? Function()? nextFireAt,
    bool? needsNotificationPermission,
    bool? notificationDenied,
    bool? needsExactAlarm,
    bool? needsBatteryOptimization,
    DhikrRepeatSound? Function()? previewSound,
    bool? showSavedNotice,
    String? Function()? errorMessage,
  }) => DhikrRepeatReady(
    savedSettings: savedSettings ?? this.savedSettings,
    settings: settings ?? this.settings,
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

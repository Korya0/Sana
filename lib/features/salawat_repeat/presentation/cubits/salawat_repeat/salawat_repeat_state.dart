import 'package:flutter/foundation.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_validation.dart';

@immutable
sealed class SalawatRepeatState {
  // Creates state
  const SalawatRepeatState();
}

final class SalawatRepeatInitial extends SalawatRepeatState {
  // Creates state
  const SalawatRepeatInitial();
}

final class SalawatRepeatLoading extends SalawatRepeatState {
  // Creates state
  const SalawatRepeatLoading();
}

final class SalawatRepeatReady extends SalawatRepeatState {
  // Creates state
  const SalawatRepeatReady({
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
  final SalawatRepeatSettingsEntity savedSettings;

  // What the screen shows and the user edits; only a save stores it
  final SalawatRepeatSettingsEntity settings;

  final DateTime? nextFireAt;
  final bool needsNotificationPermission;
  final bool notificationDenied;
  final bool needsExactAlarm;
  final bool needsBatteryOptimization;
  final SalawatRepeatSound? previewSound;
  final bool showSavedNotice;
  final String? errorMessage;

  // True when the screen holds changes the repository does not have
  bool get isDirty => settings != savedSettings;

  // The save action is offered only for a changed screen that is valid
  bool get canSave => isDirty && SalawatRepeatValidation.isValid(settings);

  // True when any permission is still missing
  bool get hasPermissionGap =>
      needsNotificationPermission ||
      needsExactAlarm ||
      needsBatteryOptimization;

  // Copies state
  SalawatRepeatReady copyWith({
    SalawatRepeatSettingsEntity? savedSettings,
    SalawatRepeatSettingsEntity? settings,
    DateTime? Function()? nextFireAt,
    bool? needsNotificationPermission,
    bool? notificationDenied,
    bool? needsExactAlarm,
    bool? needsBatteryOptimization,
    SalawatRepeatSound? Function()? previewSound,
    bool? showSavedNotice,
    String? Function()? errorMessage,
  }) => SalawatRepeatReady(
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

final class SalawatRepeatFailure extends SalawatRepeatState {
  // Creates state
  const SalawatRepeatFailure(this.message);

  final String message;
}

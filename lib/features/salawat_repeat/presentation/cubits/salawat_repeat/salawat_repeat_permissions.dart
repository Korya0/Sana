import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';

mixin SalawatRepeatPermissions on Cubit<SalawatRepeatState> {
  NotificationService get notificationService;
  SalawatRepeatReady? get readyState;
  bool get isRequestingPermission;
  set isRequestingPermission(bool value);

  Future<void> emitReady({
    required SalawatRepeatSettingsEntity saved,
    required SalawatRepeatSettingsEntity draft,
    SalawatRepeatSound? preview,
    bool showSavedNotice = false,
  });

  Future<void> rearm();

  // Notification permission
  Future<void> requestNotificationPermission() async {
    if (isRequestingPermission) return;
    final ready = readyState;
    if (ready == null) return;
    isRequestingPermission = true;
    try {
      final result = await notificationService.requestNotificationPermission();
      if (isClosed) return;
      final current = readyState;
      if (current == null) return;
      switch (result) {
        case Success(:final data):
          if (data) {
            await emitReady(
              saved: current.savedSettings,
              draft: current.settings,
              preview: current.previewSound,
            );
          } else {
            emit(
              current.copyWith(
                needsNotificationPermission: true,
                notificationDenied: true,
              ),
            );
          }
        case FailureResult(:final failure):
          emit(current.copyWith(errorMessage: () => failure.message));
      }
    } finally {
      isRequestingPermission = false;
    }
  }

  // System settings
  Future<void> openNotificationSettings() async {
    if (isRequestingPermission) return;
    isRequestingPermission = true;
    try {
      await notificationService.openNotificationSettings();
      if (isClosed) return;
      final ready = readyState;
      if (ready == null) return;
      await emitReady(
        saved: ready.savedSettings,
        draft: ready.settings,
        preview: ready.previewSound,
      );
    } finally {
      isRequestingPermission = false;
    }
  }

  // Exact alarms; a granted permission re-arms the pending alarm as exact
  // without moving the time it was set for
  Future<void> requestExactAlarms() async {
    if (isRequestingPermission) return;
    final ready = readyState;
    if (ready == null) return;
    isRequestingPermission = true;
    try {
      await notificationService.requestExactAlarms();
      if (isClosed) return;
      final current = readyState;
      if (current == null) return;
      await rearm();
    } finally {
      isRequestingPermission = false;
    }
  }

  // Battery optimization exemption
  Future<void> requestBatteryOptimizationExemption() async {
    if (isRequestingPermission) return;
    final ready = readyState;
    if (ready == null) return;
    isRequestingPermission = true;
    try {
      final result = await notificationService
          .requestIgnoreBatteryOptimizations();
      if (isClosed) return;
      final current = readyState;
      if (current == null) return;
      switch (result) {
        case Success():
          await emitReady(
            saved: current.savedSettings,
            draft: current.settings,
            preview: current.previewSound,
          );
        case FailureResult(:final failure):
          emit(current.copyWith(errorMessage: () => failure.message));
      }
    } finally {
      isRequestingPermission = false;
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';
import 'package:sana/features/salawat_repeat/domain/repositories/salawat_repeat_repository.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_permissions.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_time.dart';

class SalawatRepeatCubit extends Cubit<SalawatRepeatState>
    with WidgetsBindingObserver, SalawatRepeatPermissions {
  // Creates cubit
  SalawatRepeatCubit({
    required this.repository,
    required this.notificationService,
  }) : super(const SalawatRepeatInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final SalawatRepeatRepository repository;

  @override
  final NotificationService notificationService;

  @override
  bool isRequestingPermission = false;

  bool _isBusy = false;

  // Exact alarms only exist on Android; elsewhere the guidance is noise
  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Current ready state, when the page has one
  @override
  SalawatRepeatReady? get readyState {
    final current = state;
    return current is SalawatRepeatReady ? current : null;
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    // A preview must not outlive the screen
    await repository.stopPreview();
    return super.close();
  }

  // A permission was granted or revoked in the system settings
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (isRequestingPermission) return;
    unawaited(_refreshOnResume());
  }

  // Load
  Future<void> load() async {
    if (isClosed) return;
    emit(const SalawatRepeatLoading());

    final loaded = await repository.load();
    if (isClosed) return;
    switch (loaded) {
      case FailureResult(:final failure):
        emit(SalawatRepeatFailure(failure.message));
      case Success(:final data):
        if (data.isEnabled) {
          final resynced = await repository.resync();
          if (isClosed) return;
          switch (resynced) {
            case FailureResult(:final failure):
              await emitReady(
                saved: data,
                draft: data,
                errorMessage: () => failure.message,
              );
              return;
            case Success():
              break;
          }
        }
        await emitReady(saved: data, draft: data);
    }
  }

  // The reminder switch, on the draft only
  Future<void> setEnabled(bool isEnabled) async {
    final ready = readyState;
    if (ready == null || _isBusy) return;
    if (ready.settings.isEnabled == isEnabled) return;
    emit(
      ready.copyWith(settings: ready.settings.copyWith(isEnabled: isEnabled)),
    );
  }

  // Interval, on the draft only
  Future<void> setInterval(int minutes) async {
    final ready = readyState;
    if (ready == null || _isBusy) return;
    final clamped = SalawatRepeatConstants.clampInterval(minutes);
    if (clamped == ready.settings.intervalMinutes) return;
    emit(
      ready.copyWith(
        settings: ready.settings.copyWith(intervalMinutes: clamped),
      ),
    );
  }

  // One tap on a sound picks it and plays it; a second tap on the sound that
  // is already playing stops it
  Future<void> selectSound(SalawatRepeatSound sound) async {
    final ready = readyState;
    if (ready == null || _isBusy) return;

    if (ready.settings.sound != sound) {
      emit(ready.copyWith(settings: ready.settings.copyWith(sound: sound)));
    }
    if (ready.previewSound == sound) {
      await stopPreview();
      return;
    }

    final result = await repository.preview(sound);
    if (isClosed) return;
    final current = readyState;
    if (current == null) return;
    switch (result) {
      case Success():
        emit(current.copyWith(previewSound: () => sound));
      case FailureResult(:final failure):
        emit(current.copyWith(errorMessage: () => failure.message));
    }
  }

  // Window, on the draft only
  Future<void> setWindow(SalawatRepeatWindow window) async {
    final ready = readyState;
    if (ready == null || _isBusy) return;
    if (ready.settings.window == window) return;
    emit(ready.copyWith(settings: ready.settings.copyWith(window: window)));
  }

  // Custom window start, as a minute of the day, on the draft only
  Future<void> setCustomStart(int minuteOfDay) async {
    final ready = readyState;
    if (ready == null || _isBusy) return;
    final clamped = minuteOfDay.clamp(0, Duration.minutesPerDay - 1);
    if (clamped == ready.settings.customStartMinute) return;
    emit(
      ready.copyWith(
        settings: ready.settings.copyWith(customStartMinute: clamped),
      ),
    );
  }

  // Custom window end, as a minute of the day, on the draft only
  Future<void> setCustomEnd(int minuteOfDay) async {
    final ready = readyState;
    if (ready == null || _isBusy) return;
    final clamped = minuteOfDay.clamp(0, Duration.minutesPerDay - 1);
    if (clamped == ready.settings.customEndMinute) return;
    emit(
      ready.copyWith(
        settings: ready.settings.copyWith(customEndMinute: clamped),
      ),
    );
  }

  // Stores the draft: the only path to the repository
  Future<void> save() async {
    final ready = readyState;
    if (ready == null || _isBusy || !ready.canSave) return;

    final next = ready.settings;
    _isBusy = true;
    try {
      final result = await repository.save(next);
      if (isClosed) return;
      switch (result) {
        case Success():
          // The confirmation proves the reminder works, so it only fires while
          // the reminder is on; a failed confirmation never fails the save
          if (next.isEnabled) {
            await repository.confirm(next, _confirmationBody(next));
            if (isClosed) return;
          }
          await emitReady(
            saved: next,
            draft: next,
            preview: readyState?.previewSound ?? ready.previewSound,
            showSavedNotice: true,
          );
        case FailureResult(:final failure):
          final current = readyState;
          if (current == null) return;
          emit(current.copyWith(errorMessage: () => failure.message));
      }
    } finally {
      _isBusy = false;
    }
  }

  // Stop preview
  Future<void> stopPreview() async {
    await repository.stopPreview();
    if (isClosed) return;
    final ready = readyState;
    if (ready == null) return;
    emit(ready.copyWith(previewSound: () => null));
  }

  // Clears a shown error
  void clearError() {
    final ready = readyState;
    if (ready == null || ready.errorMessage == null) return;
    emit(ready.copyWith(errorMessage: () => null));
  }

  // Clears the saved notice
  void clearSavedNotice() {
    final ready = readyState;
    if (ready == null || !ready.showSavedNotice) return;
    emit(ready.copyWith(showSavedNotice: false));
  }

  // Re-checks the permissions and the chain when the app comes back
  Future<void> _refreshOnResume() async {
    if (readyState == null || _isBusy) return;
    await rearm();
  }

  // Re-arms the chain from the saved settings and re-reads the system state
  @override
  Future<void> rearm() async {
    final saved = readyState;
    if (saved == null) return;
    if (saved.savedSettings.isEnabled) {
      final resynced = await repository.resync();
      if (isClosed) return;
      switch (resynced) {
        case FailureResult(:final failure):
          final ready = readyState;
          if (ready == null) return;
          await emitReady(
            saved: ready.savedSettings,
            draft: ready.settings,
            preview: ready.previewSound,
            errorMessage: () => failure.message,
          );
          return;
        case Success():
          break;
      }
    }
    final ready = readyState;
    if (ready == null) return;
    await emitReady(
      saved: ready.savedSettings,
      draft: ready.settings,
      preview: ready.previewSound,
    );
  }

  // What the confirmation says the reminder will do
  String _confirmationBody(SalawatRepeatSettingsEntity settings) =>
      AppStrings.salawatRepeatConfirmBody(
        AppStrings.salawatRepeatSoundLabel(settings.sound.number),
        AppStrings.salawatRepeatIntervalEvery(settings.intervalMinutes),
        SalawatRepeatTime.windowLabel(settings, SalawatRepeatTime.plain),
      );

  // Builds the ready state from the saved settings, the draft and the system
  @override
  Future<void> emitReady({
    required SalawatRepeatSettingsEntity saved,
    required SalawatRepeatSettingsEntity draft,
    SalawatRepeatSound? preview,
    bool showSavedNotice = false,
    String? Function()? errorMessage,
  }) async {
    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;

    var needsExactAlarm = false;
    var needsBatteryOptimization = false;
    if (_isAndroid) {
      needsExactAlarm = !await notificationService.canScheduleExact();
      if (isClosed) return;
    }
    // Battery reported alongside the notification permission
    final battery = await notificationService.isIgnoringBatteryOptimizations();
    if (isClosed) return;
    switch (battery) {
      case Success(:final data):
        needsBatteryOptimization = !data;
      case FailureResult():
        // Unknown battery state counts as no gap
        break;
    }

    emit(
      SalawatRepeatReady(
        savedSettings: saved,
        settings: draft,
        needsNotificationPermission: !granted,
        needsExactAlarm: needsExactAlarm,
        needsBatteryOptimization: needsBatteryOptimization,
        previewSound: preview,
        showSavedNotice: showSavedNotice,
        errorMessage: errorMessage?.call(),
      ),
    );
  }
}

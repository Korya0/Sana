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
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_time.dart';

class SalawatRepeatCubit extends Cubit<SalawatRepeatState>
    with WidgetsBindingObserver {
  // Creates cubit
  SalawatRepeatCubit({
    required this.repository,
    required this.notificationService,
  }) : super(const SalawatRepeatInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final SalawatRepeatRepository repository;
  final NotificationService notificationService;
  bool _isBusy = false;
  bool _isRequestingPermission = false;

  // Exact alarms only exist on Android; elsewhere the guidance is noise
  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Current ready state, when the page has one
  SalawatRepeatReady? get _ready {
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
    if (_isRequestingPermission) return;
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
        DateTime? nextFire;
        if (data.isEnabled) {
          final sync = await repository.resync();
          if (isClosed) return;
          switch (sync) {
            case Success(:final data):
              nextFire = data;
            case FailureResult():
              // No next firing shown; the chain re-arms on resume
              break;
          }
        }
        await _emitReady(saved: data, draft: data, nextFireAt: nextFire);
    }
  }

  // The reminder switch, on the draft only
  Future<void> setEnabled(bool isEnabled) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (ready.settings.isEnabled == isEnabled) return;
    emit(
      ready.copyWith(settings: ready.settings.copyWith(isEnabled: isEnabled)),
    );
  }

  // Interval, on the draft only
  Future<void> setInterval(int minutes) async {
    final ready = _ready;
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
    final ready = _ready;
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
    final current = _ready;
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
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (ready.settings.window == window) return;
    emit(ready.copyWith(settings: ready.settings.copyWith(window: window)));
  }

  // Custom window start, as a minute of the day, on the draft only
  Future<void> setCustomStart(int minuteOfDay) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (minuteOfDay == ready.settings.customStartMinute) return;
    emit(
      ready.copyWith(
        settings: ready.settings.copyWith(customStartMinute: minuteOfDay),
      ),
    );
  }

  // Custom window end, as a minute of the day, on the draft only
  Future<void> setCustomEnd(int minuteOfDay) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (minuteOfDay == ready.settings.customEndMinute) return;
    emit(
      ready.copyWith(
        settings: ready.settings.copyWith(customEndMinute: minuteOfDay),
      ),
    );
  }

  // Stores the draft: the only path to the repository
  Future<void> save() async {
    final ready = _ready;
    if (ready == null || _isBusy || !ready.canSave) return;

    final next = ready.settings;
    _isBusy = true;
    try {
      final result = await repository.save(next);
      if (isClosed) return;
      switch (result) {
        case Success(:final data):
          // The confirmation proves the reminder works, so it only fires while
          // the reminder is on; a failed confirmation never fails the save
          if (next.isEnabled) {
            await repository.confirm(next, _confirmationBody(next));
            if (isClosed) return;
          }
          await _emitReady(
            saved: next,
            draft: next,
            nextFireAt: data,
            preview: _ready?.previewSound ?? ready.previewSound,
            showSavedNotice: true,
          );
        case FailureResult(:final failure):
          final current = _ready;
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
    final ready = _ready;
    if (ready == null) return;
    emit(ready.copyWith(previewSound: () => null));
  }

  // Notification permission
  Future<void> requestNotificationPermission() async {
    if (_isRequestingPermission) return;
    final ready = _ready;
    if (ready == null) return;
    _isRequestingPermission = true;
    try {
      final result = await notificationService.requestNotificationPermission();
      if (isClosed) return;
      final current = _ready;
      if (current == null) return;
      switch (result) {
        case Success(:final data):
          if (data) {
            await _emitReady(
              saved: current.savedSettings,
              draft: current.settings,
              nextFireAt: current.nextFireAt,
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
      _isRequestingPermission = false;
    }
  }

  // System settings
  Future<void> openNotificationSettings() async {
    if (_isRequestingPermission) return;
    _isRequestingPermission = true;
    try {
      await notificationService.openNotificationSettings();
      if (isClosed) return;
      final ready = _ready;
      if (ready == null) return;
      await _emitReady(
        saved: ready.savedSettings,
        draft: ready.settings,
        nextFireAt: ready.nextFireAt,
        preview: ready.previewSound,
      );
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Exact alarms; a granted permission re-arms the pending alarm as exact
  // without moving the time it was set for
  Future<void> requestExactAlarms() async {
    if (_isRequestingPermission) return;
    final ready = _ready;
    if (ready == null) return;
    _isRequestingPermission = true;
    try {
      await notificationService.requestExactAlarms();
      if (isClosed) return;
      final current = _ready;
      if (current == null) return;
      await _rearm(current.savedSettings);
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Battery optimization exemption
  Future<void> requestBatteryOptimizationExemption() async {
    if (_isRequestingPermission) return;
    final ready = _ready;
    if (ready == null) return;
    _isRequestingPermission = true;
    try {
      final result = await notificationService
          .requestIgnoreBatteryOptimizations();
      if (isClosed) return;
      final current = _ready;
      if (current == null) return;
      switch (result) {
        case Success():
          await _emitReady(
            saved: current.savedSettings,
            draft: current.settings,
            nextFireAt: current.nextFireAt,
            preview: current.previewSound,
          );
        case FailureResult(:final failure):
          emit(current.copyWith(errorMessage: () => failure.message));
      }
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Clears a shown error
  void clearError() {
    final ready = _ready;
    if (ready == null || ready.errorMessage == null) return;
    emit(ready.copyWith(errorMessage: () => null));
  }

  // Clears the saved notice
  void clearSavedNotice() {
    final ready = _ready;
    if (ready == null || !ready.showSavedNotice) return;
    emit(ready.copyWith(showSavedNotice: false));
  }

  // Re-checks the permissions and the chain when the app comes back
  Future<void> _refreshOnResume() async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    await _rearm(ready.savedSettings);
  }

  // Re-arms the chain from the saved settings and re-reads the system state
  Future<void> _rearm(SalawatRepeatSettingsEntity saved) async {
    DateTime? nextFire;
    if (saved.isEnabled) {
      final sync = await repository.resync();
      if (isClosed) return;
      switch (sync) {
        case Success(:final data):
          nextFire = data;
        case FailureResult():
          // No next firing shown; the chain re-arms on resume
          break;
      }
    }
    final ready = _ready;
    if (ready == null) return;
    await _emitReady(
      saved: saved,
      draft: ready.settings,
      nextFireAt: nextFire,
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
  Future<void> _emitReady({
    required SalawatRepeatSettingsEntity saved,
    required SalawatRepeatSettingsEntity draft,
    required DateTime? nextFireAt,
    SalawatRepeatSound? preview,
    bool showSavedNotice = false,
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
        nextFireAt: nextFireAt,
        needsNotificationPermission: !granted,
        needsExactAlarm: needsExactAlarm,
        needsBatteryOptimization: needsBatteryOptimization,
        previewSound: preview,
        showSavedNotice: showSavedNotice,
      ),
    );
  }
}

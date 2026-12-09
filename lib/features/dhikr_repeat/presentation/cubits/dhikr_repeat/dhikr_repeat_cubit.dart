import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_budget.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/domain/repositories/dhikr_repeat_repository.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_time.dart';

class DhikrRepeatCubit extends Cubit<DhikrRepeatState>
    with WidgetsBindingObserver {
  DhikrRepeatCubit({
    required this.repository,
    required this.notificationService,
  }) : super(const DhikrRepeatInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final DhikrRepeatRepository repository;
  final NotificationService notificationService;
  bool _isBusy = false;
  bool _isRequestingPermission = false;

  // Exact alarms only exist on Android; elsewhere the guidance is noise
  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Current ready state, when the page has one
  DhikrRepeatReady? get _ready {
    final current = state;
    return current is DhikrRepeatReady ? current : null;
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
    emit(const DhikrRepeatLoading());

    final loaded = await repository.load();
    if (isClosed) return;
    switch (loaded) {
      case FailureResult(:final failure):
        emit(DhikrRepeatFailure(failure.message));
      case Success(:final data):
        DateTime? nextFire;
        if (data.isEnabled) {
          final sync = await repository.resync();
          if (isClosed) return;
          if (sync case Success(:final data)) nextFire = data;
        }
        await _emitReady(data, nextFireAt: nextFire);
    }
  }

  // Toggle
  Future<void> setEnabled(bool isEnabled) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (isEnabled && !ready.canEnable) {
      emit(
        ready.copyWith(errorMessage: () => AppStrings.notificationLimitReached),
      );
      return;
    }
    await _persist(ready.settings.copyWith(isEnabled: isEnabled));
  }

  // Interval
  Future<void> setInterval(int minutes) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    final clamped = DhikrRepeatConstants.clampInterval(minutes);
    if (clamped == ready.settings.intervalMinutes) return;
    await _persist(ready.settings.copyWith(intervalMinutes: clamped));
  }

  // Sound
  Future<void> setSound(DhikrRepeatSound sound) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (ready.settings.sound == sound) return;
    await _persist(ready.settings.copyWith(sound: sound));
  }

  // Window
  Future<void> setWindow(DhikrRepeatWindow window) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (ready.settings.window == window) return;
    await _persist(ready.settings.copyWith(window: window));
  }

  // Custom window start, as a minute of the day
  Future<void> setCustomStart(int minuteOfDay) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (minuteOfDay == ready.settings.customStartMinute) return;
    await _persist(ready.settings.copyWith(customStartMinute: minuteOfDay));
  }

  // Custom window end, as a minute of the day
  Future<void> setCustomEnd(int minuteOfDay) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    if (minuteOfDay == ready.settings.customEndMinute) return;
    await _persist(ready.settings.copyWith(customEndMinute: minuteOfDay));
  }

  // Preview
  Future<void> togglePreview(DhikrRepeatSound sound) async {
    final ready = _ready;
    if (ready == null) return;
    if (ready.previewSound == sound) {
      await stopPreview();
      return;
    }
    final result = await repository.preview(sound.key);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(ready.copyWith(previewSound: () => sound));
      case FailureResult(:final failure):
        emit(ready.copyWith(errorMessage: () => failure.message));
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
    final ready = _ready;
    if (ready == null) return;
    _isRequestingPermission = true;
    try {
      final result = await notificationService.requestNotificationPermission();
      if (isClosed) return;
      switch (result) {
        case Success(:final data):
          if (data) {
            await _emitReady(ready.settings, nextFireAt: ready.nextFireAt);
          } else {
            emit(
              ready.copyWith(
                needsNotificationPermission: true,
                notificationDenied: true,
              ),
            );
          }
        case FailureResult(:final failure):
          emit(ready.copyWith(errorMessage: () => failure.message));
      }
    } finally {
      _isRequestingPermission = false;
    }
  }

  // System settings
  Future<void> openNotificationSettings() async {
    _isRequestingPermission = true;
    try {
      await notificationService.openNotificationSettings();
      if (isClosed) return;
      final ready = _ready;
      if (ready == null) return;
      await _emitReady(ready.settings, nextFireAt: ready.nextFireAt);
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Exact alarms; a granted permission re-arms the pending alarm as exact
  // without moving the time it was set for
  Future<void> requestExactAlarms() async {
    final ready = _ready;
    if (ready == null) return;
    _isRequestingPermission = true;
    try {
      await notificationService.requestExactAlarms();
      if (isClosed) return;
      await _rearm(ready.settings);
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Battery optimization exemption
  Future<void> requestBatteryOptimizationExemption() async {
    final ready = _ready;
    if (ready == null) return;
    _isRequestingPermission = true;
    try {
      final result = await notificationService
          .requestIgnoreBatteryOptimizations();
      if (isClosed) return;
      switch (result) {
        case Success():
          await _emitReady(ready.settings, nextFireAt: ready.nextFireAt);
        case FailureResult(:final failure):
          emit(ready.copyWith(errorMessage: () => failure.message));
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
    await _rearm(ready.settings);
  }

  // Re-arms the chain from the saved settings and re-reads the system state
  Future<void> _rearm(DhikrRepeatSettingsEntity settings) async {
    DateTime? nextFire;
    if (settings.isEnabled) {
      final sync = await repository.resync();
      if (isClosed) return;
      if (sync case Success(:final data)) nextFire = data;
    }
    await _emitReady(settings, nextFireAt: nextFire);
  }

  // Persists, confirms the save and re-reads the system state
  Future<void> _persist(DhikrRepeatSettingsEntity next) async {
    final ready = _ready;
    if (ready == null || _isBusy) return;
    _isBusy = true;
    final Result<DateTime?> result;
    try {
      result = await repository.save(next);
    } finally {
      _isBusy = false;
    }
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        // The confirmation proves the reminder works, so it only fires while
        // the reminder is on; a failed confirmation never fails the save
        if (next.isEnabled) {
          await repository.confirm(next, _confirmationBody(next));
          if (isClosed) return;
        }
        await _emitReady(next, nextFireAt: data, showSavedNotice: true);
      case FailureResult(:final failure):
        emit(ready.copyWith(errorMessage: () => failure.message));
    }
  }

  // What the confirmation says the reminder will do
  String _confirmationBody(DhikrRepeatSettingsEntity settings) =>
      AppStrings.dhikrRepeatConfirmBody(
        AppStrings.dhikrRepeatSoundLabel(settings.sound.number),
        AppStrings.dhikrRepeatIntervalEvery(settings.intervalMinutes),
        _windowLabel(settings),
      );

  // Window as a short phrase for the notification
  String _windowLabel(DhikrRepeatSettingsEntity settings) {
    if (settings.isAllDay) return AppStrings.dhikrRepeatWindowAllDay;
    if (settings.window == DhikrRepeatWindow.tenToTen) {
      return AppStrings.dhikrRepeatWindowTenToTen;
    }
    return AppStrings.dhikrRepeatCustomSummary(
      DhikrRepeatTime.plain(settings.customStartMinute),
      DhikrRepeatTime.plain(settings.customEndMinute),
    );
  }

  // Builds the ready state from the settings and the system state
  Future<void> _emitReady(
    DhikrRepeatSettingsEntity settings, {
    required DateTime? nextFireAt,
    bool showSavedNotice = false,
  }) async {
    final stored = notificationService.storedReminders();
    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;

    var needsExactAlarm = false;
    var needsBatteryOptimization = false;
    if (granted) {
      if (_isAndroid) {
        needsExactAlarm = !await notificationService.canScheduleExact();
        if (isClosed) return;
      }
      final battery = await notificationService
          .isIgnoringBatteryOptimizations();
      if (isClosed) return;
      if (battery case Success(:final data)) needsBatteryOptimization = !data;
    }

    emit(
      DhikrRepeatReady(
        settings: settings,
        usedSlots: stored.length + (settings.isEnabled ? 1 : 0),
        totalSlots: NotificationBudget.schedulableLimit,
        canEnable:
            settings.isEnabled ||
            NotificationBudget.canAdd(
              existing: stored,
              owner: DhikrRepeatConstants.owner,
              ownerLimit: DhikrRepeatConstants.ownerSlotLimit,
            ),
        nextFireAt: nextFireAt,
        needsNotificationPermission: !granted,
        needsExactAlarm: needsExactAlarm,
        needsBatteryOptimization: needsBatteryOptimization,
        showSavedNotice: showSavedNotice,
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/domain/constants/azkar_category_constants.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_state.dart';

class AzkarRemindersCubit extends Cubit<AzkarRemindersState>
    with WidgetsBindingObserver {
  AzkarRemindersCubit({
    required this.repository,
    required this.notificationService,
  }) : super(const AzkarRemindersInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final AzkarReminderRepository repository;
  final NotificationService notificationService;
  bool _isRequestingPermission = false;

  // Whether a reminder can be created or edited for this category
  bool canOpenReminderFor(String categoryId) {
    if (!AzkarCategoryConstants.isCategoryEligible(categoryId)) return false;
    return !_hasReachedCategoryCap(state.reminders, categoryId);
  }

  // The five-category cap: adding a new category is blocked at the cap,
  // editing an existing one is always allowed.
  bool _hasReachedCategoryCap(
    List<AzkarReminderEntity> items,
    String categoryId,
  ) {
    if (items.any((item) => item.categoryId == categoryId)) return false;
    final distinctCategories = items.map((item) => item.categoryId).toSet();
    return distinctCategories.length >=
        AzkarCategoryConstants.maxCategoriesWithReminder;
  }

  // Load
  Future<void> load() async {
    if (isClosed) return;
    final reminders = state.reminders;
    emit(AzkarRemindersLoading(reminders: reminders));
    final result = await repository.load();
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(AzkarRemindersReady(data));
      case FailureResult(:final failure):
        emit(AzkarRemindersFailure(failure, reminders: reminders));
    }
  }

  // Permission state
  Future<void> preparePermission() async {
    if (isClosed) return;
    emit(AzkarRemindersLoading(reminders: state.reminders));

    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;
    if (!granted) {
      emit(AzkarRemindersPermissionRequired(reminders: state.reminders));
      return;
    }
    await _checkGuidance();
  }

  // Checks battery optimization and exact alarms after the permission is
  // granted. Failures are surfaced through the failure state, never dropped.
  Future<void> _checkGuidance() async {
    final battery = await notificationService.isIgnoringBatteryOptimizations();
    if (isClosed) return;
    switch (battery) {
      case FailureResult(:final failure):
        _fail(failure);
        return;
      case Success(data: final isIgnoring):
        final needsBatteryOptimization = !isIgnoring;
        final canScheduleExact = await notificationService.canScheduleExact();
        if (isClosed) return;
        if (needsBatteryOptimization || !canScheduleExact) {
          emit(
            AzkarRemindersGuidance(
              reminders: state.reminders,
              needsBatteryOptimization: needsBatteryOptimization,
              needsExactAlarm: !canScheduleExact,
            ),
          );
        } else {
          emit(AzkarRemindersReady(state.reminders));
        }
    }
  }

  // Asks for the battery optimization exemption, then rechecks
  Future<void> requestBatteryOptimizationExemption() async {
    if (isClosed) return;
    emit(AzkarRemindersLoading(reminders: state.reminders));

    final result = await notificationService
        .requestIgnoreBatteryOptimizations();
    if (isClosed) return;
    switch (result) {
      case Success():
        await _checkGuidance();
      case FailureResult(:final failure):
        _fail(failure);
    }
  }

  // Asks for exact alarms, reschedules, then rechecks
  Future<void> requestExactAlarms() async {
    if (isClosed) return;
    emit(AzkarRemindersLoading(reminders: state.reminders));

    await notificationService.requestExactAlarms();
    if (isClosed) return;
    await notificationService.refreshAfterPermissionChange(now: DateTime.now());
    if (isClosed) return;
    await _checkGuidance();
  }

  // Save
  Future<void> save({
    required String categoryId,
    required String categoryName,
    required int hour,
    required int minute,
    required Set<int> weekdays,
    required DateTime now,
  }) async {
    if (isClosed) return;
    if (!AzkarCategoryConstants.isCategoryEligible(categoryId)) {
      _fail(const GeneralFailure(message: AppStrings.azkarReminderSaveError));
      return;
    }
    emit(AzkarRemindersLoading(reminders: state.reminders));

    final loaded = await repository.load();
    if (loaded case FailureResult(:final failure)) {
      _fail(failure);
      return;
    }
    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;
    if (!granted) {
      emit(AzkarRemindersPermissionRequired(reminders: state.reminders));
      return;
    }

    if (loaded is! Success<List<AzkarReminderEntity>>) return;
    final items = loaded.data;
    if (_hasReachedCategoryCap(items, categoryId)) {
      _fail(
        const GeneralFailure(message: AppStrings.azkarReminderLimitReached),
      );
      return;
    }

    final id = '${AzkarReminderConstants.notificationIdPrefix}$categoryId';
    final reminder = AzkarReminderEntity(
      categoryId: categoryId,
      categoryName: categoryName,
      notificationId: id,
      hour: hour,
      minute: minute,
      weekdays: weekdays,
    );
    final previous = items
        .where((item) => item.notificationId == id)
        .firstOrNull;

    await _persistAndSchedule(
      items: items,
      reminder: reminder,
      previous: previous,
      now: now,
    );
  }

  // Persist-then-schedule, reconciling a failed schedule so no orphan
  // notification or lost previous record remains.
  Future<void> _persistAndSchedule({
    required List<AzkarReminderEntity> items,
    required AzkarReminderEntity reminder,
    required AzkarReminderEntity? previous,
    required DateTime now,
  }) async {
    // Persist first: a schedule without a record is an orphan notification
    // the UI can never cancel.
    final persisted = await repository.save(reminder);
    if (persisted case FailureResult(:final failure)) {
      _fail(failure);
      return;
    }

    final scheduled = await notificationService.schedule(
      _notificationFor(reminder),
      now: now,
    );
    if (scheduled case FailureResult(:final failure)) {
      await _reconcileFailedSchedule(
        previous: previous,
        reminder: reminder,
        now: now,
      );
      _fail(failure);
      return;
    }

    if (isClosed) return;
    emit(
      AzkarRemindersReady([
        ...items.where(
          (item) => item.notificationId != reminder.notificationId,
        ),
        reminder,
      ]),
    );
  }

  // A failed schedule must not leave a record behind (or lose the previous
  // one when editing).
  Future<void> _reconcileFailedSchedule({
    required AzkarReminderEntity? previous,
    required AzkarReminderEntity reminder,
    required DateTime now,
  }) async {
    if (previous != null) {
      final restored = await repository.save(previous);
      if (restored is Success) {
        final rescheduled = await notificationService.schedule(
          _notificationFor(previous),
          now: now,
        );
        if (rescheduled is Success) return;
      }
    }
    // Without a reliable record + schedule pair, drop both sides.
    await repository.delete(reminder.notificationId);
    await notificationService.cancel(reminder.notificationId);
  }

  AppNotification _notificationFor(
    AzkarReminderEntity reminder,
  ) => AppNotification(
    id: reminder.notificationId,
    owner: AzkarReminderConstants.owner,
    title: reminder.categoryName,
    body: AppStrings.azkarReminderBody(reminder.categoryName),
    hour: reminder.hour,
    minute: reminder.minute,
    weekdays: reminder.weekdays,
    payload:
        '${AzkarReminderConstants.owner}${NotificationConstants.payloadSeparator}${reminder.categoryId}',
  );

  // Delete
  Future<void> delete(String notificationId) async {
    if (isClosed) return;
    emit(AzkarRemindersLoading(reminders: state.reminders));

    // Remove the record first: if it fails, the schedule must stay untouched.
    final result = await repository.delete(notificationId);
    if (result case FailureResult(:final failure)) {
      _fail(failure);
      return;
    }
    await notificationService.cancel(notificationId);
    if (isClosed) return;
    emit(
      AzkarRemindersReady(
        state.reminders
            .where((item) => item.notificationId != notificationId)
            .toList(),
      ),
    );
  }

  // Delete by category, reminder-sheet path: targets come from state and
  // the updated list is emitted. The data-level path
  // (AzkarReminderCleanerImpl, used by CustomAzkarCubit) loads targets from
  // the repository and cancels notifications itself. Reminders reload when
  // the sheet opens, before either path runs.
  Future<Result<void>> deleteByCategory(String categoryId) async {
    if (isClosed) {
      return const FailureResult(GeneralFailure(message: 'cubit_closed'));
    }
    emit(AzkarRemindersLoading(reminders: state.reminders));

    final targets = state.reminders
        .where((item) => item.categoryId == categoryId)
        .toList();

    // Same ordering as delete(): no schedule is cancelled before its record.
    final result = await repository.deleteByCategory(categoryId);
    switch (result) {
      case Success():
        // Finish the cancellation even if the cubit closed meanwhile,
        // otherwise the notification would outlive its record.
        for (final item in targets) {
          await notificationService.cancel(item.notificationId);
        }
        if (isClosed) return result;
        emit(
          AzkarRemindersReady(
            state.reminders
                .where((item) => item.categoryId != categoryId)
                .toList(),
          ),
        );
      case FailureResult(:final failure):
        _fail(failure);
    }
    return result;
  }

  // Permission
  Future<void> requestPermission() async {
    if (isClosed) return;
    _isRequestingPermission = true;
    emit(AzkarRemindersLoading(reminders: state.reminders));

    try {
      final result = await notificationService.requestNotificationPermission();
      if (isClosed) return;
      switch (result) {
        case Success(data: final granted):
          if (granted) {
            await _checkGuidance();
          } else {
            _fail(
              const PermissionFailure(
                message: AppStrings.notificationDeniedTitle,
              ),
            );
          }
        case FailureResult(:final failure):
          _fail(failure);
      }
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Settings
  Future<void> openSettings() => notificationService.openNotificationSettings();

  // Recheck after returning from system settings
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isRequestingPermission) {
      unawaited(_recheckPermissionOnResume());
    }
  }

  Future<void> _recheckPermissionOnResume() async {
    if (isClosed) return;
    final current = state;
    final wasDenied =
        current is AzkarRemindersFailure &&
        current.failure is PermissionFailure;

    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;

    if (granted) {
      await _checkGuidance();
      return;
    }

    // Keep the denied guidance visible once denied instead of bouncing back
    // to the rationale sheet when the system permission dialog closes.
    if (!wasDenied) {
      emit(AzkarRemindersPermissionRequired(reminders: state.reminders));
    }
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }

  // Fail
  void _fail(Failure failure) {
    if (isClosed) return;
    emit(AzkarRemindersFailure(failure, reminders: state.reminders));
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_cleaner.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_state.dart';

class AzkarRemindersCubit extends Cubit<AzkarRemindersState>
    with WidgetsBindingObserver
    implements AzkarReminderCleaner {
  AzkarRemindersCubit({
    required this.repository,
    required this.notificationService,
  }) : super(const AzkarRemindersState()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final AzkarReminderRepository repository;
  final NotificationService notificationService;
  bool _isRequestingPermission = false;

  // Whether a reminder can be created or edited for this category
  bool canOpenReminderFor(String categoryId) {
    if (!AzkarReminderConstants.isCategoryEligible(categoryId)) return false;
    if (state.reminders.any((item) => item.categoryId == categoryId)) {
      return true;
    }
    final distinctCategories =
        state.reminders.map((item) => item.categoryId).toSet();
    return distinctCategories.length <
        AzkarReminderConstants.maxCategoriesWithReminder;
  }

  // Load
  void load() {
    if (isClosed) return;
    emit(state.copyWith(status: AzkarRemindersStatus.loading));
    final result = repository.load();
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: AzkarRemindersStatus.ready,
            reminders: data,
            clearMessage: true,
          ),
        );
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: AzkarRemindersStatus.failure,
            message: failure.message,
          ),
        );
    }
  }

  // Permission state
  Future<void> preparePermission() async {
    if (isClosed) return;
    emit(state.copyWith(status: AzkarRemindersStatus.loading));

    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;
    emit(
      granted
          ? state.copyWith(status: AzkarRemindersStatus.ready)
          : state.copyWith(status: AzkarRemindersStatus.permissionRequired),
    );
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
    if (!AzkarReminderConstants.isCategoryEligible(categoryId)) {
      _fail(AppStrings.azkarReminderSaveError);
      return;
    }
    emit(state.copyWith(status: AzkarRemindersStatus.loading));

    final loaded = repository.load();
    if (loaded case FailureResult(:final failure)) {
      _fail(failure.message);
      return;
    }
    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;
    if (!granted) {
      emit(state.copyWith(status: AzkarRemindersStatus.permissionRequired));
      return;
    }

    final items = (loaded as Success<List<AzkarReminderEntity>>).data;
    final belongsToExistingCategory =
        items.any((item) => item.categoryId == categoryId);
    final distinctCategories = items.map((item) => item.categoryId).toSet();
    if (!belongsToExistingCategory &&
        distinctCategories.length >=
            AzkarReminderConstants.maxCategoriesWithReminder) {
      _fail(AppStrings.azkarReminderLimitReached);
      return;
    }

    final id =
        '${AzkarReminderConstants.notificationIdPrefix}$categoryId';
    final reminder = AzkarReminderEntity(
      categoryId: categoryId,
      categoryName: categoryName,
      notificationId: id,
      hour: hour,
      minute: minute,
      weekdays: weekdays,
    );

    final scheduled = await notificationService.schedule(
      AppNotification(
        id: id,
        owner: AzkarReminderConstants.owner,
        title: categoryName,
        body: AppStrings.azkarReminderBody(categoryName),
        hour: hour,
        minute: minute,
        weekdays: weekdays,
        payload:
            '${AzkarReminderConstants.owner}${NotificationConstants.payloadSeparator}$categoryId',
      ),
      now: now,
    );
    if (isClosed) return;
    if (scheduled case FailureResult(:final failure)) {
      _fail(failure.message);
      return;
    }

    final saved = await repository.save(reminder);
    if (isClosed) return;
    switch (saved) {
      case Success():
        emit(
          state.copyWith(
            status: AzkarRemindersStatus.ready,
            reminders: [
              ...items.where((item) => item.notificationId != id),
              reminder,
            ],
            clearMessage: true,
          ),
        );
      case FailureResult(:final failure):
        _fail(failure.message);
    }
  }

  // Delete
  Future<void> delete(String notificationId) async {
    if (isClosed) return;
    emit(state.copyWith(status: AzkarRemindersStatus.loading));

    await notificationService.cancel(notificationId);
    if (isClosed) return;

    final result = await repository.delete(notificationId);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: AzkarRemindersStatus.ready,
            reminders: state.reminders
                .where((item) => item.notificationId != notificationId)
                .toList(),
            clearMessage: true,
          ),
        );
      case FailureResult(:final failure):
        _fail(failure.message);
    }
  }

  // Delete by category
  @override
  Future<void> deleteByCategory(String categoryId) async {
    if (isClosed) return;
    emit(state.copyWith(status: AzkarRemindersStatus.loading));

    final targets = state.reminders
        .where((item) => item.categoryId == categoryId)
        .toList();
    for (final item in targets) {
      await notificationService.cancel(item.notificationId);
      if (isClosed) return;
    }

    final result = await repository.deleteByCategory(categoryId);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: AzkarRemindersStatus.ready,
            reminders: state.reminders
                .where((item) => item.categoryId != categoryId)
                .toList(),
            clearMessage: true,
          ),
        );
      case FailureResult(:final failure):
        _fail(failure.message);
    }
  }

  // Permission
  Future<void> requestPermission() async {
    if (isClosed) return;
    _isRequestingPermission = true;
    emit(state.copyWith(status: AzkarRemindersStatus.loading));

    try {
      final result = await notificationService.requestNotificationPermission();
      if (isClosed) return;
      switch (result) {
        case Success(data: final granted):
          if (granted) {
            emit(
              state.copyWith(
                status: AzkarRemindersStatus.ready,
                clearMessage: true,
              ),
            );
          } else {
            _fail(AppStrings.notificationDeniedTitle);
          }
        case FailureResult(:final failure):
          _fail(failure.message);
      }
    } finally {
      _isRequestingPermission = false;
    }
  }

  // Exact alarms
  Future<void> requestExactAlarms() => notificationService.requestExactAlarms();

  // Settings
  Future<void> openSettings() => notificationService.openNotificationSettings();

  // Battery settings
  Future<void> openBatterySettings() =>
      notificationService.openNotificationSettings();

  // Recheck after returning from system settings
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isRequestingPermission) {
      unawaited(_recheckPermissionOnResume());
    }
  }

  Future<void> _recheckPermissionOnResume() async {
    if (isClosed) return;
    final wasDenied =
        state.status == AzkarRemindersStatus.failure &&
        state.message == AppStrings.notificationDeniedTitle;

    final granted = await notificationService.hasNotificationPermission();
    if (isClosed) return;

    if (granted) {
      if (state.status != AzkarRemindersStatus.ready) {
        emit(
          state.copyWith(
            status: AzkarRemindersStatus.ready,
            clearMessage: true,
          ),
        );
      }
      return;
    }

    // Keep the denied guidance visible once denied instead of bouncing back
    // to the rationale sheet when the system permission dialog closes.
    if (!wasDenied) {
      emit(state.copyWith(status: AzkarRemindersStatus.permissionRequired));
    }
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }

  // Fail
  void _fail(String message) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: AzkarRemindersStatus.failure,
        message: message,
      ),
    );
  }
}

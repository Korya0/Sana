import 'package:flutter/foundation.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

@immutable
sealed class AzkarRemindersState {
  // Creates state
  const AzkarRemindersState({this.reminders = const []});

  /// Reminders known when the state was emitted.
  final List<AzkarReminderEntity> reminders;

  // True when reminders are loaded and no permission or error is pending.
  bool get isReady => this is AzkarRemindersReady;

  // True when the notification permission must be requested first.
  bool get needsPermission => this is AzkarRemindersPermissionRequired;

  // True when the last operation failed.
  bool get hasFailed => this is AzkarRemindersFailure;
}

final class AzkarRemindersInitial extends AzkarRemindersState {
  // Creates state
  const AzkarRemindersInitial();
}

final class AzkarRemindersLoading extends AzkarRemindersState {
  // Creates state
  const AzkarRemindersLoading({super.reminders});
}

final class AzkarRemindersReady extends AzkarRemindersState {
  // Creates state
  const AzkarRemindersReady(List<AzkarReminderEntity> reminders)
    : super(reminders: reminders);
}

final class AzkarRemindersFailure extends AzkarRemindersState {
  // Creates state
  const AzkarRemindersFailure(this.failure, {super.reminders});

  final Failure failure;
}

final class AzkarRemindersPermissionRequired extends AzkarRemindersState {
  // Creates state
  const AzkarRemindersPermissionRequired({super.reminders});
}

// The form is usable, but delivery may be blocked by system settings.
final class AzkarRemindersGuidance extends AzkarRemindersState {
  // Creates state
  const AzkarRemindersGuidance({
    required this.needsBatteryOptimization,
    required this.needsExactAlarm,
    super.reminders,
  });

  final bool needsBatteryOptimization;
  final bool needsExactAlarm;
}

import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

enum AzkarRemindersStatus {
  initial,
  loading,
  ready,
  failure,
  permissionRequired,
}

class AzkarRemindersState {
  const AzkarRemindersState({
    this.status = AzkarRemindersStatus.initial,
    this.reminders = const [],
    this.message,
  });

  final AzkarRemindersStatus status;
  final List<AzkarReminderEntity> reminders;
  final String? message;

  // Copies state
  AzkarRemindersState copyWith({
    AzkarRemindersStatus? status,
    List<AzkarReminderEntity>? reminders,
    String? message,
    bool clearMessage = false,
  }) =>
      AzkarRemindersState(
        status: status ?? this.status,
        reminders: reminders ?? this.reminders,
        message: clearMessage ? null : message ?? this.message,
      );
}

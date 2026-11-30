class AzkarReminderEntity {
  const AzkarReminderEntity({
    required this.categoryId,
    required this.categoryName,
    required this.notificationId,
    required this.hour,
    required this.minute,
    required this.weekdays,
  });

  final String categoryId;
  final String categoryName;
  final String notificationId;
  final int hour;
  final int minute;
  final Set<int> weekdays;

  // Copies entity
  AzkarReminderEntity copyWith({
    String? categoryId,
    String? categoryName,
    String? notificationId,
    int? hour,
    int? minute,
    Set<int>? weekdays,
  }) =>
      AzkarReminderEntity(
        categoryId: categoryId ?? this.categoryId,
        categoryName: categoryName ?? this.categoryName,
        notificationId: notificationId ?? this.notificationId,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        weekdays: weekdays ?? this.weekdays,
      );
}

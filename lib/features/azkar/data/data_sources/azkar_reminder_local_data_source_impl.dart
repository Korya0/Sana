import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

class AzkarReminderLocalDataSourceImpl
    implements AzkarReminderLocalDataSource {
  const AzkarReminderLocalDataSourceImpl(this._store);

  final AppKeyValueStore _store;

  // Load
  @override
  List<AzkarReminderEntity> load() {
    final raw = _store.read<String>(AzkarReminderConstants.storageKey);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => AzkarReminderEntity(
            categoryId: item[AzkarReminderConstants.keyCategoryId] as String,
            categoryName:
                item[AzkarReminderConstants.keyCategoryName] as String,
            notificationId:
                item[AzkarReminderConstants.keyNotificationId] as String,
            hour: item[AzkarReminderConstants.keyHour] as int,
            minute: item[AzkarReminderConstants.keyMinute] as int,
            weekdays: (item[AzkarReminderConstants.keyWeekdays] as List<dynamic>)
                .map((day) => day as int)
                .toSet(),
          ),
        )
        .toList();
  }

  // Save
  @override
  Future<void> save(List<AzkarReminderEntity> reminders) => _store.write(
        AzkarReminderConstants.storageKey,
        jsonEncode(
          reminders
              .map(
                (item) => <String, Object>{
                  AzkarReminderConstants.keyCategoryId: item.categoryId,
                  AzkarReminderConstants.keyCategoryName: item.categoryName,
                  AzkarReminderConstants.keyNotificationId: item.notificationId,
                  AzkarReminderConstants.keyHour: item.hour,
                  AzkarReminderConstants.keyMinute: item.minute,
                  AzkarReminderConstants.keyWeekdays: item.weekdays.toList()
                    ..sort(),
                },
              )
              .toList(),
        ),
      );
}

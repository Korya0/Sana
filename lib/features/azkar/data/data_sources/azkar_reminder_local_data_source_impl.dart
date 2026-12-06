import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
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
    final raw = _store.read<String>(AppStorageKeys.azkarReminders);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) {
          final json = item as Map<String, dynamic>;
          return AzkarReminderEntity(
            categoryId: _read<String>(
              json,
              AzkarReminderConstants.keyCategoryId,
              AzkarReminderConstants.legacyKeyCategoryId,
            ),
            categoryName: _read<String>(
              json,
              AzkarReminderConstants.keyCategoryName,
              AzkarReminderConstants.legacyKeyCategoryName,
            ),
            notificationId: _read<String>(
              json,
              AzkarReminderConstants.keyNotificationId,
              AzkarReminderConstants.legacyKeyNotificationId,
            ),
            hour: json[AzkarReminderConstants.keyHour] as int,
            minute: json[AzkarReminderConstants.keyMinute] as int,
            weekdays: (json[AzkarReminderConstants.keyWeekdays] as List<dynamic>)
                .map((day) => day as int)
                .toSet(),
          );
        })
        .toList();
  }

  // Reads the current key first, falling back to the legacy camelCase key.
  static T _read<T>(Map<String, dynamic> json, String key, String legacyKey) =>
      (json[key] ?? json[legacyKey]) as T;

  // Save
  @override
  Future<void> save(List<AzkarReminderEntity> reminders) => _store.write(
        AppStorageKeys.azkarReminders,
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

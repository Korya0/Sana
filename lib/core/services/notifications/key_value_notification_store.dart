import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/services/notifications/notification_store.dart';

class KeyValueNotificationStore implements NotificationStore {
  const KeyValueNotificationStore(this._store);

  final AppKeyValueStore _store;

  // Load
  @override
  List<AppNotification> load() {
    final raw = _store.read<String>(NotificationConstants.storageKey);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => AppNotification(
            id: item[NotificationConstants.keyId] as String,
            owner: item[NotificationConstants.keyOwner] as String,
            title: item[NotificationConstants.keyTitle] as String,
            body: item[NotificationConstants.keyBody] as String,
            hour: item[NotificationConstants.keyHour] as int,
            minute: item[NotificationConstants.keyMinute] as int,
            weekdays: (item[NotificationConstants.keyWeekdays] as List<dynamic>)
                .map((day) => day as int)
                .toSet(),
          ),
        )
        .toList();
  }

  // Save
  @override
  Future<void> save(List<AppNotification> notifications) => _store.write(
        NotificationConstants.storageKey,
        jsonEncode(
          notifications
              .map(
                (item) => <String, Object>{
                  NotificationConstants.keyId: item.id,
                  NotificationConstants.keyOwner: item.owner,
                  NotificationConstants.keyTitle: item.title,
                  NotificationConstants.keyBody: item.body,
                  NotificationConstants.keyHour: item.hour,
                  NotificationConstants.keyMinute: item.minute,
                  NotificationConstants.keyWeekdays: item.weekdays.toList()
                    ..sort(),
                },
              )
              .toList(),
        ),
      );
}

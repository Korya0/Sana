import 'dart:async';
import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';

class KeyValueNotificationStore implements NotificationStore {
  const KeyValueNotificationStore(
    this._store, [
    this._logger = const AppLogger(),
  ]);

  final AppKeyValueStore _store;
  final AppLogger _logger;

  // Load
  @override
  List<AppNotification> load() {
    final Object? stored;
    try {
      stored = _store.read<Object>(NotificationConstants.storageKey);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'KeyValueNotificationStore: load failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }

    if (stored == null) return const [];
    if (stored is! String) {
      // A non-string value can never be a saved reminder list.
      _backupUnreadable('$stored');
      return const [];
    }
    if (stored.trim().isEmpty) return const [];

    try {
      return _decode(stored);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'KeyValueNotificationStore: unreadable storage',
        error: error,
        stackTrace: stackTrace,
      );
      _backupUnreadable(stored);
      return const [];
    }
  }

  // Save
  @override
  Future<void> save(List<AppNotification> notifications) => _store.write(
        NotificationConstants.storageKey,
        jsonEncode({
          NotificationConstants.storageVersionKey:
              NotificationConstants.storageVersion,
          NotificationConstants.storageItemsKey: notifications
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
                  NotificationConstants.keyPayload: ?item.payload,
                },
              )
              .toList(),
        }),
      );

  // Decodes the versioned envelope or the legacy plain list
  List<AppNotification> _decode(String raw) {
    final decoded = jsonDecode(raw);

    final List<dynamic> items;
    if (decoded is List<dynamic>) {
      items = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded[NotificationConstants.storageItemsKey] is List<dynamic>) {
      items =
          decoded[NotificationConstants.storageItemsKey] as List<dynamic>;
    } else {
      throw const FormatException('Unexpected notification storage shape');
    }

    return items.map(_toNotification).toList();
  }

  // Maps one stored reminder; a cast error marks the blob unreadable
  AppNotification _toNotification(dynamic item) {
    final json = item as Map<String, dynamic>;
    return AppNotification(
      id: json[NotificationConstants.keyId] as String,
      owner: json[NotificationConstants.keyOwner] as String,
      title: json[NotificationConstants.keyTitle] as String,
      body: json[NotificationConstants.keyBody] as String,
      hour: json[NotificationConstants.keyHour] as int,
      minute: json[NotificationConstants.keyMinute] as int,
      weekdays: (json[NotificationConstants.keyWeekdays] as List<dynamic>)
          .map((day) => day as int)
          .toSet(),
      payload: json[NotificationConstants.keyPayload] as String?,
    );
  }

  // Backs up unreadable data without blocking the synchronous load
  void _backupUnreadable(String raw) {
    unawaited(_backup(raw));
  }

  // Keeps the first backup so older recoverable data is never overwritten
  Future<void> _backup(String raw) async {
    try {
      final existing = _store.read<String>(
        NotificationConstants.unreadableStorageKey,
      );
      if (existing != null) return;
      await _store.write(NotificationConstants.unreadableStorageKey, raw);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'KeyValueNotificationStore: backup failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

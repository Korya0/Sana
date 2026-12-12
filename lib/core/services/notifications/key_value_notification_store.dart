import 'dart:async';
import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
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
      stored = _store.read<Object>(AppStorageKeys.activeNotifications);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'KeyValueNotificationStore: load failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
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
        report: false,
      );
      _backupUnreadable(stored);
      return const [];
    }
  }

  // Save
  @override
  Future<void> save(List<AppNotification> notifications) => _store.write(
    AppStorageKeys.activeNotifications,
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
              NotificationConstants.keyWeekdays: item.weekdays.toList()..sort(),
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
    } else if (decoded is Map<String, dynamic>) {
      final version = decoded[NotificationConstants.storageVersionKey];
      if (version != NotificationConstants.storageVersion) {
        throw FormatException(
          'Unsupported notification storage version: $version',
        );
      }
      final rawItems = decoded[NotificationConstants.storageItemsKey];
      if (rawItems is! List<dynamic>) {
        throw const FormatException('Unexpected notification storage shape');
      }
      items = rawItems;
    } else {
      throw const FormatException('Unexpected notification storage shape');
    }

    final notifications = <AppNotification>[];
    for (final item in items) {
      try {
        notifications.add(_toNotification(item));
      } on Object catch (error, stackTrace) {
        _logger.error(
          'KeyValueNotificationStore: skipped unreadable notification',
          error: error,
          stackTrace: stackTrace,
          report: false,
        );
      }
    }
    return notifications;
  }

  // Maps one stored reminder; a bad field throws so the caller skips it
  AppNotification _toNotification(Object? item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Notification item is not an object');
    }
    final json = item;
    return AppNotification(
      id: _requiredString(json, NotificationConstants.keyId),
      owner: _requiredString(json, NotificationConstants.keyOwner),
      title: _requiredString(json, NotificationConstants.keyTitle),
      body: _requiredString(json, NotificationConstants.keyBody),
      hour: _requiredInt(json, NotificationConstants.keyHour),
      minute: _requiredInt(json, NotificationConstants.keyMinute),
      weekdays: _requiredWeekdays(json, NotificationConstants.keyWeekdays),
      payload: _optionalString(json, NotificationConstants.keyPayload),
    );
  }

  // Reads a required string field or throws FormatException
  String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      throw FormatException('Notification field "$key" is not a string');
    }
    return value;
  }

  // Reads a required int field or throws FormatException
  int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Notification field "$key" is not an int');
    }
    return value;
  }

  // Reads required weekday ints or throws FormatException
  Set<int> _requiredWeekdays(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! List<dynamic>) {
      throw FormatException('Notification field "$key" is not a list');
    }
    final weekdays = <int>{};
    for (final day in value) {
      if (day is! int) {
        throw FormatException('Notification field "$key" has a non-int day');
      }
      weekdays.add(day);
    }
    return weekdays;
  }

  // Reads an optional string field or throws FormatException
  String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) {
      throw FormatException('Notification field "$key" is not a string');
    }
    return value;
  }

  // Backs up unreadable data without blocking the synchronous load
  void _backupUnreadable(String raw) {
    unawaited(_backup(raw));
  }

  // Keeps the first backup so older recoverable data is never overwritten
  Future<void> _backup(String raw) async {
    try {
      final existing = _store.read<String>(
        AppStorageKeys.activeNotificationsUnreadable,
      );
      if (existing != null) return;
      await _store.write(AppStorageKeys.activeNotificationsUnreadable, raw);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'KeyValueNotificationStore: backup failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
  }
}

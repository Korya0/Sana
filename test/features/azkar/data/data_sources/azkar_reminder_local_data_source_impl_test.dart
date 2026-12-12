import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source_impl.dart';
import 'package:sana/features/azkar/data/data_sources/versioned_list_store.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

class _FakeKeyValueStore implements AppKeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  late _FakeKeyValueStore store;
  late AzkarReminderLocalDataSourceImpl dataSource;

  group('AzkarReminderLocalDataSourceImpl', () {
    setUp(() {
      store = _FakeKeyValueStore();
      dataSource = AzkarReminderLocalDataSourceImpl(store, const AppLogger());
    });

    const reminder = AzkarReminderEntity(
      categoryId: 'morning',
      categoryName: 'Morning',
      notificationId: 'azkar_morning',
      hour: 8,
      minute: 30,
      weekdays: {1, 3, 5},
    );

    List<dynamic> storedItems() {
      final decoded =
          jsonDecode(store.values[AppStorageKeys.azkarReminders] as String)
              as Map<String, dynamic>;
      expect(decoded[VersionedListStore.storageVersionKey], 1);
      return decoded[VersionedListStore.storageItemsKey] as List<dynamic>;
    }

    test('returns an empty list when nothing is stored', () async {
      expect(await dataSource.load(), isEmpty);
      expect(dataSource.hasUnreadableData, isFalse);
    });

    test('save writes a versioned envelope with snake_case keys', () async {
      await dataSource.saveReminder(reminder);

      final json = storedItems().single as Map<String, dynamic>;

      expect(json[AzkarReminderConstants.keyCategoryId], 'morning');
      expect(json[AzkarReminderConstants.keyCategoryName], 'Morning');
      expect(json[AzkarReminderConstants.keyNotificationId], 'azkar_morning');
      expect(json[AzkarReminderConstants.keyHour], 8);
      expect(json[AzkarReminderConstants.keyMinute], 30);
      expect(json[AzkarReminderConstants.keyWeekdays], [1, 3, 5]);
      expect(json.containsKey('categoryId'), isFalse);
      expect(json.containsKey('categoryName'), isFalse);
      expect(json.containsKey('notificationId'), isFalse);
    });

    test('save and load preserve every field', () async {
      await dataSource.saveReminder(reminder);

      final loaded = (await dataSource.load()).single;

      expect(loaded.categoryId, reminder.categoryId);
      expect(loaded.categoryName, reminder.categoryName);
      expect(loaded.notificationId, reminder.notificationId);
      expect(loaded.hour, reminder.hour);
      expect(loaded.minute, reminder.minute);
      expect(loaded.weekdays, reminder.weekdays);
    });

    test('loads a legacy bare list with camelCase keys', () async {
      store.values[AppStorageKeys.azkarReminders] = jsonEncode([
        <String, Object>{
          'categoryId': 'morning',
          'categoryName': 'Morning',
          'notificationId': 'azkar_morning',
          'hour': 8,
          'minute': 30,
          'weekdays': [1, 3, 5],
        },
      ]);

      final loaded = (await dataSource.load()).single;

      expect(loaded.categoryId, 'morning');
      expect(loaded.categoryName, 'Morning');
      expect(loaded.notificationId, 'azkar_morning');
      expect(loaded.hour, 8);
      expect(loaded.minute, 30);
      expect(loaded.weekdays, {1, 3, 5});
    });

    test('prefers the new snake_case keys over the legacy ones', () async {
      store.values[AppStorageKeys.azkarReminders] = jsonEncode([
        <String, Object>{
          'category_id': 'new',
          'categoryId': 'old',
          'category_name': 'New',
          'categoryName': 'Old',
          'notification_id': 'azkar_new',
          'notificationId': 'azkar_old',
          'hour': 5,
          'minute': 15,
          'weekdays': [2],
        },
      ]);

      final loaded = (await dataSource.load()).single;

      expect(loaded.categoryId, 'new');
      expect(loaded.categoryName, 'New');
      expect(loaded.notificationId, 'azkar_new');
    });

    test('mixes legacy and current keys field by field', () async {
      store.values[AppStorageKeys.azkarReminders] = jsonEncode([
        <String, Object>{
          'category_id': 'morning',
          'categoryName': 'Morning',
          'notificationId': 'azkar_morning',
          'hour': 8,
          'minute': 30,
          'weekdays': [1],
        },
      ]);

      final loaded = (await dataSource.load()).single;

      expect(loaded.categoryId, 'morning');
      expect(loaded.categoryName, 'Morning');
      expect(loaded.notificationId, 'azkar_morning');
    });

    test('skips a corrupt record and keeps the readable ones', () async {
      store.values[AppStorageKeys.azkarReminders] = jsonEncode({
        VersionedListStore.storageVersionKey: 1,
        VersionedListStore.storageItemsKey: [
          <String, Object>{
            'category_id': 'morning',
            'category_name': 'Morning',
            'notification_id': 'azkar_morning',
            // Missing hour: this record must be skipped, not fatal.
            'minute': 30,
            'weekdays': [1],
          },
          <String, Object>{
            'category_id': 'sleep',
            'category_name': 'Sleep',
            'notification_id': 'azkar_sleep',
            'hour': 22,
            'minute': 0,
            'weekdays': [7],
          },
        ],
      });

      final loaded = await dataSource.load();

      expect(loaded, hasLength(1));
      expect(loaded.single.categoryId, 'sleep');
    });

    test('flags a totally unreadable payload', () async {
      store.values[AppStorageKeys.azkarReminders] = 'not json';

      expect(await dataSource.load(), isEmpty);
      expect(dataSource.hasUnreadableData, isTrue);
      expect(
        store.values[AppStorageKeys.azkarRemindersUnreadable],
        'not json',
      );
    });
  });
}

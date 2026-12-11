import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source_impl.dart';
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

  setUp(() {
    store = _FakeKeyValueStore();
    dataSource = AzkarReminderLocalDataSourceImpl(store);
  });

  const reminder = AzkarReminderEntity(
    categoryId: 'morning',
    categoryName: 'Morning',
    notificationId: 'azkar_morning',
    hour: 8,
    minute: 30,
    weekdays: {1, 3, 5},
  );

  List<dynamic> storedJson() =>
      jsonDecode(
            store.values[AppStorageKeys.azkarReminders] as String,
          )
          as List<dynamic>;

  test('returns an empty list when nothing is stored', () {
    expect(dataSource.load(), isEmpty);
  });

  test('save writes snake_case JSON keys', () async {
    await dataSource.save([reminder]);

    final json = storedJson().single as Map<String, dynamic>;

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
    await dataSource.save([reminder]);

    final loaded = dataSource.load().single;

    expect(loaded.categoryId, reminder.categoryId);
    expect(loaded.categoryName, reminder.categoryName);
    expect(loaded.notificationId, reminder.notificationId);
    expect(loaded.hour, reminder.hour);
    expect(loaded.minute, reminder.minute);
    expect(loaded.weekdays, reminder.weekdays);
  });

  test('loads a payload written with the legacy camelCase keys', () {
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

    final loaded = dataSource.load().single;

    expect(loaded.categoryId, 'morning');
    expect(loaded.categoryName, 'Morning');
    expect(loaded.notificationId, 'azkar_morning');
    expect(loaded.hour, 8);
    expect(loaded.minute, 30);
    expect(loaded.weekdays, {1, 3, 5});
  });

  test('prefers the new snake_case keys over the legacy ones', () {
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

    final loaded = dataSource.load().single;

    expect(loaded.categoryId, 'new');
    expect(loaded.categoryName, 'New');
    expect(loaded.notificationId, 'azkar_new');
  });

  test('mixes legacy and current keys field by field', () {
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

    final loaded = dataSource.load().single;

    expect(loaded.categoryId, 'morning');
    expect(loaded.categoryName, 'Morning');
    expect(loaded.notificationId, 'azkar_morning');
  });
}

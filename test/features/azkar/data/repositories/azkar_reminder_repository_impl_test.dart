import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source_impl.dart';
import 'package:sana/features/azkar/data/repositories/azkar_reminder_repository_impl.dart';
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

AzkarReminderEntity reminder(String categoryId) => AzkarReminderEntity(
  categoryId: categoryId,
  categoryName: 'category $categoryId',
  notificationId: 'reminder-$categoryId',
  hour: 8,
  minute: 30,
  weekdays: const {1, 3, 5},
);

void main() {
  late _FakeKeyValueStore store;
  late AzkarReminderRepositoryImpl repository;

  group('AzkarReminderRepositoryImpl', () {
    setUp(() {
      store = _FakeKeyValueStore();
      repository = AzkarReminderRepositoryImpl(
        AzkarReminderLocalDataSourceImpl(store, const AppLogger()),
        const AppLogger(),
      );
    });

    test('save and load preserve every field', () async {
      await repository.save(reminder('morning'));

      final loaded =
          ((await repository.load()) as Success<List<AzkarReminderEntity>>)
              .data;

      expect(loaded, hasLength(1));
      expect(loaded.first.categoryId, 'morning');
      expect(loaded.first.categoryName, 'category morning');
      expect(loaded.first.notificationId, 'reminder-morning');
      expect(loaded.first.hour, 8);
      expect(loaded.first.minute, 30);
      expect(loaded.first.weekdays, {1, 3, 5});
    });

    test('saving the same notification id replaces the old reminder', () async {
      await repository.save(reminder('morning'));
      await repository.save(
        reminder('morning').copyWith(hour: 9),
      );

      final loaded =
          ((await repository.load()) as Success<List<AzkarReminderEntity>>)
              .data;
      expect(loaded, hasLength(1));
      expect(loaded.first.hour, 9);
    });

    test('deleteByCategory removes only that category reminders', () async {
      await repository.save(reminder('morning'));
      await repository.save(reminder('sleep'));

      await repository.deleteByCategory('morning');

      final loaded =
          ((await repository.load()) as Success<List<AzkarReminderEntity>>)
              .data;
      expect(loaded, hasLength(1));
      expect(loaded.first.categoryId, 'sleep');
    });
  });
}

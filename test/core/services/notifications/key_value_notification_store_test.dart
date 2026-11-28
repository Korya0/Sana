import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/key_value_notification_store.dart';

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
  test('stored reminders keep their fields across save and load', () async {
    final keyValue = _FakeKeyValueStore();
    final store = KeyValueNotificationStore(keyValue);
    const reminder = AppNotification(
      id: 'azkar-morning',
      owner: 'azkar',
      title: 'title',
      body: 'body',
      hour: 8,
      minute: 30,
      weekdays: {1, 3, 5},
    );

    await store.save([reminder]);
    final loaded = store.load();

    expect(loaded, hasLength(1));
    expect(loaded.first.id, 'azkar-morning');
    expect(loaded.first.owner, 'azkar');
    expect(loaded.first.hour, 8);
    expect(loaded.first.minute, 30);
    expect(loaded.first.weekdays, {1, 3, 5});
  });

  test('load returns an empty list when nothing is stored', () {
    final store = KeyValueNotificationStore(_FakeKeyValueStore());

    expect(store.load(), isEmpty);
  });
}

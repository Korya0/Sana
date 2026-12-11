import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/key_value_notification_store.dart';
import 'package:sana/core/utils/app_logger.dart';

class _FakeKeyValueStore implements AppKeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _RecordingLogger extends AppLogger {
  final List<String> messages = <String>[];
  final List<Object?> errors = <Object?>[];
  final List<StackTrace?> stackTraces = <StackTrace?>[];

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    messages.add(message);
    errors.add(error);
    stackTraces.add(stackTrace);
  }
}

void main() {
  late _FakeKeyValueStore keyValue;
  late _RecordingLogger logger;
  late KeyValueNotificationStore store;

  setUp(() {
    keyValue = _FakeKeyValueStore();
    logger = _RecordingLogger();
    store = KeyValueNotificationStore(keyValue, logger);
  });

  test('stored reminders keep their fields across save and load', () async {
    const reminder = AppNotification(
      id: 'azkar-morning',
      owner: 'azkar',
      title: 'title',
      body: 'body',
      hour: 8,
      minute: 30,
      weekdays: {1, 3, 5},
      payload: 'azkar:morning',
    );

    await store.save([reminder]);
    final loaded = store.load();

    expect(keyValue.values.keys, contains('active_notifications'));
    expect(loaded, hasLength(1));
    expect(loaded.first.id, 'azkar-morning');
    expect(loaded.first.owner, 'azkar');
    expect(loaded.first.hour, 8);
    expect(loaded.first.minute, 30);
    expect(loaded.first.weekdays, {1, 3, 5});
    expect(loaded.first.payload, 'azkar:morning');
  });

  test('save writes the versioned envelope', () async {
    await store.save([]);

    final decoded =
        jsonDecode(keyValue.values['active_notifications']! as String)
            as Map<String, dynamic>;
    expect(decoded['version'], 1);
    expect(decoded['items'], isEmpty);
  });

  test('load reads the versioned envelope', () {
    keyValue.values['active_notifications'] = jsonEncode({
      'version': 1,
      'items': [
        {
          'id': 'azkar-morning',
          'owner': 'azkar',
          'title': 'title',
          'body': 'body',
          'hour': 8,
          'minute': 0,
          'weekdays': [1, 3],
        },
      ],
    });

    final loaded = store.load();

    expect(loaded.single.id, 'azkar-morning');
    expect(loaded.single.weekdays, {1, 3});
    expect(logger.messages, isEmpty);
  });

  test('load returns an empty list when nothing is stored', () {
    expect(store.load(), isEmpty);
  });

  test('load accepts reminders stored before the payload field existed', () {
    keyValue.values['active_notifications'] = jsonEncode([
      {
        'id': 'azkar-morning',
        'owner': 'azkar',
        'title': 'title',
        'body': 'body',
        'hour': 8,
        'minute': 0,
        'weekdays': [1, 3],
      },
    ]);

    final loaded = store.load();

    expect(loaded.single.id, 'azkar-morning');
    expect(loaded.single.payload, isNull);
    expect(logger.messages, isEmpty);
  });

  test('load backs up unreadable JSON and returns an empty list', () {
    keyValue.values['active_notifications'] = '{not json';

    expect(store.load(), isEmpty);

    expect(keyValue.values['active_notifications_unreadable'], '{not json');
    expect(
      logger.messages,
      ['KeyValueNotificationStore: unreadable storage'],
    );
    expect(logger.errors.single, isA<FormatException>());
    expect(logger.stackTraces.single, isNotNull);
  });

  test('load backs up an unexpected storage shape', () {
    keyValue.values['active_notifications'] = jsonEncode({'items': 'nope'});

    expect(store.load(), isEmpty);

    expect(
      keyValue.values['active_notifications_unreadable'],
      '{"items":"nope"}',
    );
    expect(
      logger.messages,
      ['KeyValueNotificationStore: unreadable storage'],
    );
    expect(logger.errors.single, isA<FormatException>());
  });

  test('load backs up an item with a wrong field type', () {
    final raw = jsonEncode([
      {
        'id': 'azkar-morning',
        'owner': 'azkar',
        'title': 'title',
        'body': 'body',
        'hour': 'eight',
        'minute': 0,
        'weekdays': [1],
      },
    ]);
    keyValue.values['active_notifications'] = raw;

    expect(store.load(), isEmpty);

    expect(keyValue.values['active_notifications_unreadable'], raw);
    expect(logger.errors.single, isA<TypeError>());
  });

  test('load backs up a non-string stored value', () {
    keyValue.values['active_notifications'] = 42;

    expect(store.load(), isEmpty);

    expect(keyValue.values['active_notifications_unreadable'], '42');
  });

  test('load keeps the first backup copy', () {
    keyValue.values['active_notifications_unreadable'] = 'older';
    keyValue.values['active_notifications'] = '{not json';

    expect(store.load(), isEmpty);

    expect(keyValue.values['active_notifications_unreadable'], 'older');
  });
}

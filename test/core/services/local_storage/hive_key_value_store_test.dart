import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/services/local_storage/hive_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Box<dynamic> box;
  late HiveKeyValueStore store;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('sana_hive_store_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
    await Hive.initFlutter();
    box = await Hive.openBox<dynamic>('hive_key_value_store_test');
    store = HiveKeyValueStore.withBox(box);
  });

  tearDown(() async {
    await box.clear();
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows may still hold the box file briefly; harmless leftover.
    }
  });

  group('HiveKeyValueStore', () {
    test('round-trips write, read and delete', () async {
      await store.write<String>('name', 'sana');
      await store.write<int>('count', 3);
      await store.write<double>('ratio', 1.5);
      await store.write<bool>('enabled', true);

      expect(store.read<String>('name'), 'sana');
      expect(store.read<int>('count'), 3);
      expect(store.read<double>('ratio'), 1.5);
      expect(store.read<bool>('enabled'), isTrue);
      expect(store.read<String>('missing'), isNull);

      await store.write<String>('name', 'updated');
      expect(store.read<String>('name'), 'updated');

      await store.delete('name');
      expect(store.read<String>('name'), isNull);
      expect(store.read<int>('count'), 3);
    });

    test('accepts num values for int, double and num reads', () async {
      await box.put('int_value', 20);
      expect(store.read<double>('int_value'), 20.0);
      expect(store.read<int>('int_value'), 20);
      expect(store.read<num>('int_value'), 20);

      await box.put('double_value', 7.9);
      expect(store.read<double>('double_value'), 7.9);
      expect(store.read<int>('double_value'), 7);
      expect(store.read<num>('double_value'), 7.9);
    });

    test('returns null instead of throwing on a type mismatch', () async {
      await box.put('theme_key', 42);
      expect(store.read<String>('theme_key'), isNull);
      expect(store.read<bool>('theme_key'), isNull);
      expect(store.read<int>('theme_key'), 42);

      await box.put('name_key', 'sana');
      expect(store.read<int>('name_key'), isNull);
      expect(store.read<double>('name_key'), isNull);
      expect(store.read<String>('name_key'), 'sana');
    });

    test('open() survives a corrupt box by recreating it empty', () async {
      if (Hive.isBoxOpen(AppStorageKeys.boxName)) {
        await Hive.box<dynamic>(AppStorageKeys.boxName).close();
      }
      final boxFile = File(
        '${tempDir.path}/${AppStorageKeys.boxName}.hive',
      );
      // A frame with a valid CRC but an unknown value type makes Hive
      // throw while opening the box (plain garbage is auto-recovered).
      await boxFile.writeAsBytes(_unreadableBoxBytes(), flush: true);

      // Hive also completes its internal opening future with the open
      // error; capture zone errors so that expected noise does not fail
      // the test.
      HiveKeyValueStore? opened;
      await runZonedGuarded<Future<void>>(() async {
        opened = await HiveKeyValueStore.open();
      }, (error, stackTrace) {});

      expect(opened, isNotNull);
      final recovered = opened!;
      expect(recovered.read<String>('anything'), isNull);
      await recovered.write<String>('after_recovery', 'ok');
      expect(recovered.read<String>('after_recovery'), 'ok');

      await Hive.box<dynamic>(AppStorageKeys.boxName).close();
    });
  });
}

/// Builds a Hive frame whose value has the unknown type id 255.
List<int> _unreadableBoxBytes() {
  const frameWithoutCrc = <int>[
    14, 0, 0, 0, // Frame length, including this field and the CRC.
    0, // Uint key type.
    1, 0, 0, 0, // Key 1.
    255, // Unknown value type id.
  ];
  final crc = _crc32(frameWithoutCrc);
  return [
    ...frameWithoutCrc,
    crc & 0xFF,
    (crc >> 8) & 0xFF,
    (crc >> 16) & 0xFF,
    (crc >> 24) & 0xFF,
  ];
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    for (var bit = 0; bit < 8; bit++) {
      final inputBit = (byte >> bit) & 1;
      final shiftedOut = (crc & 1) ^ inputBit;
      crc >>= 1;
      if (shiftedOut != 0) crc ^= 0xEDB88320;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

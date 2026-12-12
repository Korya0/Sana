import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';

class HiveKeyValueStore implements AppKeyValueStore {
  HiveKeyValueStore._(this._box);

  /// Creates a store wrapping an already-open box.
  @visibleForTesting
  HiveKeyValueStore.withBox(this._box);

  final Box<dynamic> _box;
  final Set<String> _typeMismatchLoggedKeys = {};

  /// Opens the app box, recreating it empty once if opening fails.
  static Future<HiveKeyValueStore> open() async {
    try {
      await Hive.initFlutter();
      final box = await Hive.openBox<dynamic>(AppStorageKeys.boxName);
      return HiveKeyValueStore._(box);
    } on Object catch (error, stackTrace) {
      const AppLogger().error(
        'HiveKeyValueStore: open failed; deleting box and retrying',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
    try {
      await _deleteAppBoxFromDisk();
      final box = await Hive.openBox<dynamic>(AppStorageKeys.boxName);
      return HiveKeyValueStore._(box);
    } on Object catch (error, stackTrace) {
      const AppLogger().error(
        'HiveKeyValueStore: reopen after deleting box failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      rethrow;
    }
  }

  /// Deletes the app box from disk.
  ///
  /// Hive does not await closing a box whose open failed, so its file
  /// handles may still be releasing (visible on Windows); retry briefly
  /// instead of failing the recreate attempt outright.
  static Future<void> _deleteAppBoxFromDisk() async {
    const maxAttempts = 10;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        await Hive.deleteBoxFromDisk(AppStorageKeys.boxName);
        return;
      } on FileSystemException {
        if (attempt == maxAttempts) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }
  }

  // Writes stored value
  @override
  Future<void> write<T>(String key, T value) async {
    try {
      await _box.put(key, value);
    } on Object catch (error, stackTrace) {
      const AppLogger().error(
        'HiveKeyValueStore: write failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Reads stored value
  @override
  T? read<T>(String key) {
    final value = _box.get(key);
    if (value == null) return null;
    if (value is T) return value;
    if (value is num) {
      if (T == double) return value.toDouble() as T;
      if (T == int && value.isFinite) return value.toInt() as T;
      if (T == num) return value as T;
    }
    final logKey = '$key:${value.runtimeType}';
    if (_typeMismatchLoggedKeys.add(logKey)) {
      const AppLogger().warning(
        'HiveKeyValueStore: type mismatch for $key '
        '(${value.runtimeType}); returning null',
        report: false,
      );
    }
    return null;
  }

  // Deletes stored value
  @override
  Future<void> delete(String key) => _box.delete(key);
}

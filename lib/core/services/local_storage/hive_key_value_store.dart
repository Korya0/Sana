import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';

class HiveKeyValueStore implements AppKeyValueStore {
  HiveKeyValueStore._(this._box);

  final Box<dynamic> _box;

  /// Opens the app box.
  static Future<HiveKeyValueStore> open() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>(AppStorageKeys.boxName);
    return HiveKeyValueStore._(box);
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
  T? read<T>(String key) => _box.get(key) as T?;

  // Deletes stored value
  @override
  Future<void> delete(String key) => _box.delete(key);

  // Checks key presence
  bool contains(String key) => _box.containsKey(key);

  // Clears stored data
  Future<void> clear() async {
    await _box.clear();
  }
}

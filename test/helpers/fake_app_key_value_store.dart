import 'package:sana/core/services/local_storage/app_key_value_store.dart';

class FakeAppKeyValueStore implements AppKeyValueStore {
  final Map<String, Object?> values = {};
  Object? writeError;
  Object? readError;

  @override
  Future<void> write<T>(String key, T value) async {
    if (writeError != null) throw writeError!;
    values[key] = value;
  }

  @override
  T? read<T>(String key) {
    if (readError != null) throw readError!;
    return values[key] as T?;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

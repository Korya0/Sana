import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';

class MaktabaRecentDataSourceImpl implements MaktabaRecentDataSource {
  const MaktabaRecentDataSourceImpl(this._store);

  final AppKeyValueStore _store;

  @override
  List<String> readIds() {
    // Hive may hand back either List<String> or List<dynamic>, so the cast
    // goes through Object? first instead of assuming one concrete type.
    final raw = _store.read<List<dynamic>>(
      AppStorageKeys.maktabaRecentBookIds,
    );
    if (raw == null) return <String>[];
    return <String>[
      for (final id in raw)
        if (id is String) id,
    ];
  }

  @override
  Future<void> writeIds(List<String> ids) => _store.write(
    AppStorageKeys.maktabaRecentBookIds,
    List<String>.of(ids),
  );
}

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';

class MaktabaReadingPositionDataSourceImpl
    implements MaktabaReadingPositionDataSource {
  const MaktabaReadingPositionDataSourceImpl(this._store);

  final AppKeyValueStore _store;

  @override
  MaktabaReadingPositionEntity? read(String key) {
    // Hive may hand back Map<dynamic, dynamic> or a typed map, and a missing
    // or malformed entry must read as "never opened" instead of throwing.
    final raw = _store.read<Map<dynamic, dynamic>>(
      AppStorageKeys.maktabaReadingPositions,
    );
    final entry = raw == null ? null : raw[key];
    if (entry is! Map) return null;
    return MaktabaReadingPositionEntity(
      section: entry['section'] is String ? entry['section'] as String : null,
      sectionNumber: entry['sectionNumber'] is int
          ? entry['sectionNumber'] as int
          : null,
      offset: entry['offset'] is num ? (entry['offset'] as num).toDouble() : 0,
      progress: entry['progress'] is num
          ? (entry['progress'] as num).toDouble()
          : 0,
    );
  }

  @override
  Future<void> write(String key, MaktabaReadingPositionEntity position) {
    final raw = _store.read<Map<dynamic, dynamic>>(
      AppStorageKeys.maktabaReadingPositions,
    );
    final positions = <String, Map<String, Object?>>{
      if (raw != null)
        for (final item in raw.entries)
          if (item.key is String && item.value is Map)
            item.key as String: Map<String, Object?>.from(item.value as Map),
    };
    positions[key] = <String, Object?>{
      'section': position.section,
      'sectionNumber': position.sectionNumber,
      'offset': position.offset,
      'progress': position.progress,
    };
    return _store.write(AppStorageKeys.maktabaReadingPositions, positions);
  }
}

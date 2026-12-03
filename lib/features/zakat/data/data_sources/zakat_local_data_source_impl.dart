import 'dart:convert';

import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source.dart';
import 'package:sana/features/zakat/data/models/zakat_saved_data_model.dart';

/// Local storage implementation for zakat state.
class ZakatLocalDataSourceImpl implements ZakatLocalDataSource {
  // Creates data source
  ZakatLocalDataSourceImpl(this._storage, this._logger);

  final AppKeyValueStore _storage;
  final AppLogger _logger;

  // Reads data
  @override
  Future<ZakatSavedDataModel> read() async {
    final raw = _storage.read<String>(AppStorageKeys.zakatState);
    if (raw == null || raw.isEmpty) {
      return ZakatSavedDataModel.fromJson(const <String, dynamic>{});
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw const FormatException('Zakat state must be a JSON object');
      }
      final map = Map<String, dynamic>.from(decoded);
      final version = map[ZakatConstants.versionKey];
      if (version != ZakatConstants.schemaVersion) {
        await _backupAndClear(raw, 'version mismatch: $version');
        return ZakatSavedDataModel.fromJson(const <String, dynamic>{});
      }
      return ZakatSavedDataModel.fromJson(map);
    } on Object catch (error, stackTrace) {
      await _backupAndClear(raw, error.toString(), stackTrace: stackTrace);
      return ZakatSavedDataModel.fromJson(const <String, dynamic>{});
    }
  }

  // Writes data
  @override
  Future<void> write(ZakatSavedDataModel data) async {
    final json = jsonEncode(data.toJson());
    await _storage.write<String>(AppStorageKeys.zakatState, json);
  }

  Future<void> _backupAndClear(
    String raw,
    String reason, {
    StackTrace? stackTrace,
  }) async {
    final existingUnreadable = _storage.read<String>(
      AppStorageKeys.zakatStateUnreadable,
    );
    if (existingUnreadable == null) {
      await _storage.write<String>(AppStorageKeys.zakatStateUnreadable, raw);
    }
    await _storage.delete(AppStorageKeys.zakatState);
    _logger.error(
      'ZakatLocalDataSource: unreadable state cleared ($reason)',
      error: reason,
      stackTrace: stackTrace,
    );
  }
}

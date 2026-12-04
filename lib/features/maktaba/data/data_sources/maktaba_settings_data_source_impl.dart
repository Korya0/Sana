import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';

class MaktabaSettingsDataSourceImpl implements MaktabaSettingsDataSource {
  const MaktabaSettingsDataSourceImpl(this._store);

  final AppKeyValueStore _store;

  @override
  MaktabaSettingsEntity read() => MaktabaSettingsEntity(
    useJsDelivr: _store.read<bool>(AppStorageKeys.maktabaUseJsDelivr) ?? false,
    hideShia: _store.read<bool>(AppStorageKeys.maktabaHideShia) ?? false,
    hideHomeTotal:
        _store.read<bool>(AppStorageKeys.maktabaHomeTotalHidden) ?? false,
    readerFontSize: MaktabaSettingsEntity.clampReaderFontSize(
      _store.read<double>(AppStorageKeys.maktabaReaderFontSize) ??
          MaktabaSettingsEntity.defaultReaderFontSize,
    ),
    readerMode: MaktabaReaderMode.fromStorage(
      _store.read<String>(AppStorageKeys.maktabaReaderMode),
    ),
  );

  @override
  Future<void> write(MaktabaSettingsEntity settings) async {
    await _store.write(
      AppStorageKeys.maktabaUseJsDelivr,
      settings.useJsDelivr,
    );
    await _store.write(AppStorageKeys.maktabaHideShia, settings.hideShia);
    await _store.write(
      AppStorageKeys.maktabaHomeTotalHidden,
      settings.hideHomeTotal,
    );
    await _store.write(
      AppStorageKeys.maktabaReaderFontSize,
      settings.readerFontSize,
    );
    await _store.write(
      AppStorageKeys.maktabaReaderMode,
      settings.readerMode.name,
    );
  }
}

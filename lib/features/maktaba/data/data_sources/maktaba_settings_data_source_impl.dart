import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';

class MaktabaSettingsDataSourceImpl implements MaktabaSettingsDataSource {
  const MaktabaSettingsDataSourceImpl(this._store);

  final AppKeyValueStore _store;

  @override
  MaktabaSettingsEntity read() => MaktabaSettingsEntity(
    useJsDelivr: _store.read<bool>(AppStorageKeys.maktabaUseJsDelivr) ?? false,
    hideShia: _store.read<bool>(AppStorageKeys.maktabaHideShia) ?? false,
    readerFontSize: MaktabaSettingsEntity.clampReaderFontSize(
      _store.read<double>(AppStorageKeys.maktabaReaderFontSize) ??
          MaktabaSettingsEntity.defaultReaderFontSize,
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
      AppStorageKeys.maktabaReaderFontSize,
      settings.readerFontSize,
    );
  }
}

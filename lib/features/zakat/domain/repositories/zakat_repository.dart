import 'package:sana/core/error/result.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';

abstract interface class ZakatRepository {
  // Loads data
  Future<Result<ZakatSavedDataEntity>> load();

  // Saves data
  Future<Result<void>> save(ZakatSavedDataEntity data);
}

import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source.dart';
import 'package:sana/features/zakat/data/models/zakat_saved_data_model.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';

/// Repository implementation for zakat local persistence.
class ZakatRepositoryImpl implements ZakatRepository {
  // Creates repository
  ZakatRepositoryImpl(this._local, this._logger);

  final ZakatLocalDataSource _local;
  final AppLogger _logger;

  // Loads data
  @override
  Future<Result<ZakatSavedDataEntity>> load() async {
    try {
      final data = await _local.read();
      return Result.success(data);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'ZakatRepository: load failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.zakatLoadError),
      );
    }
  }

  // Saves data
  @override
  Future<Result<void>> save(ZakatSavedDataEntity data) async {
    try {
      await _local.write(ZakatSavedDataModel.fromEntity(data));
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'ZakatRepository: save failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.zakatSaveError),
      );
    }
  }
}

import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';

mixin MaktabaRepositoryReadingPositionMixin {
  AppLogger get logger;
  MaktabaReadingPositionDataSource get readingPositionDataSource;

  // Last reading position of a book, or null when it was never opened
  Future<Result<MaktabaReadingPositionEntity?>> getReadingPosition(
    String key,
  ) async {
    try {
      return Result.success(readingPositionDataSource.read(key));
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getReadingPosition failed for $key',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Reading positions live in local storage and can be read synchronously
  MaktabaReadingPositionEntity? readingPositionSnapshot(String key) {
    try {
      return readingPositionDataSource.read(key);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: readingPositionSnapshot failed for $key',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  // Persists the reading position of one book
  Future<Result<void>> saveReadingPosition(
    String key,
    MaktabaReadingPositionEntity position,
  ) async {
    try {
      await readingPositionDataSource.write(key, position);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: saveReadingPosition failed for $key',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }
}

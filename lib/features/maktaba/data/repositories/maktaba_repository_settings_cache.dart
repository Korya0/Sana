import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

mixin MaktabaRepositorySettingsCacheMixin {
  AppLogger get logger;
  MaktabaSettingsDataSource get settingsDataSource;
  MaktabaCacheDataSource get cacheDataSource;
  MaktabaDownloadedDataSource get downloadedDataSource;
  List<BookEntity>? get downloadedSnapshot;
  set downloadedSnapshot(List<BookEntity>? value);
  Map<String, ParsedBookEntity> get parsedBooks;
  Map<String, Map<int, String>> get tafsirCache;
  Map<String, List<PassageEntity>> get hadithCache;
  set quranFuture(Future<List<List<PassageEntity>>>? value);
  set quranSnapshot(List<List<PassageEntity>>? value);

  // Reads the saved library settings
  Future<Result<MaktabaSettingsEntity>> getSettings() async {
    try {
      return Result.success(settingsDataSource.read());
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaSettingsLoadError),
      );
    }
  }

  // Persists the library settings
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings) async {
    try {
      await settingsDataSource.write(settings);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: updateSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaSettingsSaveError),
      );
    }
  }

  // Total size of the downloaded texts in megabytes
  Future<Result<double>> getCacheSizeMegabytes() async {
    try {
      return Result.success(await cacheDataSource.sizeMegabytes());
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getCacheSizeMegabytes failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Deletes every downloaded text
  Future<Result<void>> clearCache() async {
    try {
      await cacheDataSource.clear();
      await downloadedDataSource.writeIds(<String>[]);
      downloadedSnapshot = <BookEntity>[];
      parsedBooks.clear();
      tafsirCache.clear();
      hadithCache.clear();
      quranFuture = null;
      quranSnapshot = null;
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: clearCache failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaClearCacheError),
      );
    }
  }
}

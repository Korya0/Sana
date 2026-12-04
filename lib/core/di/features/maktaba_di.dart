import 'package:get_it/get_it.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source_impl.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_impl.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_cache_size_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_downloaded_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/search_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';

void setupMaktabaDependencies(GetIt sl) {
  // Data sources
  sl
    ..registerLazySingleton<MaktabaCatalogDataSource>(
      () => const MaktabaCatalogDataSourceImpl(),
    )
    ..registerLazySingleton<MaktabaRemoteDataSource>(
      MaktabaRemoteDataSourceImpl.new,
    )
    ..registerLazySingleton<MaktabaCacheDataSource>(
      MaktabaCacheDataSourceImpl.new,
    )
    ..registerLazySingleton<MaktabaSettingsDataSource>(
      () => MaktabaSettingsDataSourceImpl(sl<AppKeyValueStore>()),
    )
    ..registerLazySingleton<MaktabaDownloadedDataSource>(
      () => MaktabaDownloadedDataSourceImpl(sl<AppKeyValueStore>()),
    )
    ..registerLazySingleton<MaktabaRecentDataSource>(
      () => MaktabaRecentDataSourceImpl(sl<AppKeyValueStore>()),
    )
    ..registerLazySingleton<MaktabaReadingPositionDataSource>(
      () => MaktabaReadingPositionDataSourceImpl(sl<AppKeyValueStore>()),
    )
    // Repository
    ..registerLazySingleton<MaktabaRepository>(
      () => MaktabaRepositoryImpl(
        catalogDataSource: sl(),
        remoteDataSource: sl(),
        cacheDataSource: sl(),
        downloadedDataSource: sl(),
        settingsDataSource: sl(),
        recentDataSource: sl(),
        readingPositionDataSource: sl(),
        logger: sl<AppLogger>(),
      ),
    )
    // Use cases
    ..registerLazySingleton(() => GetMaktabaCategoriesUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaBooksUseCase(sl()))
    ..registerLazySingleton(() => SearchMaktabaBooksUseCase(sl()))
    ..registerLazySingleton(() => FindMaktabaBookUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaBookContentUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaHadithSectionsUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaHadithSectionUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaTafsirSurahUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaQuranSurahUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaSettingsUseCase(sl()))
    ..registerLazySingleton(() => UpdateMaktabaSettingsUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaCacheSizeUseCase(sl()))
    ..registerLazySingleton(() => ClearMaktabaCacheUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaRecentBooksUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaDownloadedBooksUseCase(sl()))
    ..registerLazySingleton(() => MarkMaktabaBookOpenedUseCase(sl()))
    ..registerLazySingleton(() => DownloadMaktabaBookUseCase(sl()))
    ..registerLazySingleton(() => DeleteMaktabaBookDownloadUseCase(sl()))
    ..registerLazySingleton(() => IsMaktabaBookDownloadedUseCase(sl()))
    ..registerLazySingleton(() => GetMaktabaReadingPositionUseCase(sl()))
    ..registerLazySingleton(() => SaveMaktabaReadingPositionUseCase(sl()))
    // Cubits
    ..registerFactory(
      () => MaktabaHomeCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => MaktabaMyBooksCubit(sl()))
    ..registerFactory(() => MaktabaBooksCubit(sl()))
    ..registerFactory(
      () => MaktabaReaderCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => MaktabaSearchCubit(sl()))
    ..registerFactory(
      () => MaktabaSettingsCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory(() => MaktabaTafsirCubit(sl(), sl(), sl(), sl()))
    ..registerFactory(
      () => MaktabaBookDetailsCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    );
}

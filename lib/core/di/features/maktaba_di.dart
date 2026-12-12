import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_bookmark_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_bookmark_data_source_impl.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source_impl.dart';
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
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_recent_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';

void setupMaktabaDependencies(GetIt sl) {
  // One shared Dio: the timeouts are set once here, never inside the feature.
  if (!sl.isRegistered<Dio>()) {
    sl.registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 15),
        ),
      ),
    );
  }

  sl
    // Data sources
    ..registerLazySingleton<MaktabaCatalogDataSource>(
      MaktabaCatalogDataSourceImpl.new,
    )
    ..registerLazySingleton<MaktabaRemoteDataSource>(
      () => MaktabaRemoteDataSourceImpl(sl<Dio>()),
    )
    ..registerLazySingleton<MaktabaSettingsDataSource>(
      () => MaktabaSettingsDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MaktabaRecentDataSource>(
      () => MaktabaRecentDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MaktabaReadingPositionDataSource>(
      () => MaktabaReadingPositionDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MaktabaBookmarkDataSource>(
      () => MaktabaBookmarkDataSourceImpl(sl()),
    )
    // Repository
    ..registerLazySingleton<MaktabaRepository>(
      () => MaktabaRepositoryImpl(
        catalogDataSource: sl(),
        remoteDataSource: sl(),
        settingsDataSource: sl(),
        recentDataSource: sl(),
        readingPositionDataSource: sl(),
        bookmarkDataSource: sl(),
      ),
    )
    // Use cases
    ..registerLazySingleton<GetMaktabaCategoriesUseCase>(
      () => GetMaktabaCategoriesUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaBooksUseCase>(
      () => GetMaktabaBooksUseCase(sl()),
    )
    ..registerLazySingleton<FindMaktabaBookUseCase>(
      () => FindMaktabaBookUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaRecentBooksUseCase>(
      () => GetMaktabaRecentBooksUseCase(sl()),
    )
    ..registerLazySingleton<MarkMaktabaBookOpenedUseCase>(
      () => MarkMaktabaBookOpenedUseCase(sl()),
    )
    ..registerLazySingleton<RemoveMaktabaRecentBookUseCase>(
      () => RemoveMaktabaRecentBookUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaBookContentUseCase>(
      () => GetMaktabaBookContentUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaHadithSectionsUseCase>(
      () => GetMaktabaHadithSectionsUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaHadithSectionUseCase>(
      () => GetMaktabaHadithSectionUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaReadingPositionUseCase>(
      () => GetMaktabaReadingPositionUseCase(sl()),
    )
    ..registerLazySingleton<SaveMaktabaReadingPositionUseCase>(
      () => SaveMaktabaReadingPositionUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaSettingsUseCase>(
      () => GetMaktabaSettingsUseCase(sl()),
    )
    ..registerLazySingleton<UpdateMaktabaSettingsUseCase>(
      () => UpdateMaktabaSettingsUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaBookmarksUseCase>(
      () => GetMaktabaBookmarksUseCase(sl()),
    )
    ..registerLazySingleton<SaveMaktabaBookmarkUseCase>(
      () => SaveMaktabaBookmarkUseCase(sl()),
    )
    ..registerLazySingleton<RemoveMaktabaBookmarkUseCase>(
      () => RemoveMaktabaBookmarkUseCase(sl()),
    )
    // Cubits
    ..registerFactory<MaktabaBooksCubit>(
      () => MaktabaBooksCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<MaktabaContinueReadingCubit>(
      () => MaktabaContinueReadingCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<MaktabaReaderCubit>(
      () => MaktabaReaderCubit(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
      ),
    )
    ..registerFactory<MaktabaBookmarksCubit>(
      () => MaktabaBookmarksCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<MaktabaBookDetailsCubit>(
      () => MaktabaBookDetailsCubit(sl(), sl(), sl(), sl()),
    );
}

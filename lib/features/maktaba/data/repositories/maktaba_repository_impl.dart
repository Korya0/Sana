import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_content.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_delete_download.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_downloaded_list.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_downloads.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_files.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_hadith.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_index.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_reading_position.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_recent.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_search.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_settings_cache.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_tafsir.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class MaktabaRepositoryImpl
    with
        MaktabaRepositoryIndexMixin,
        MaktabaRepositorySearchMixin,
        MaktabaRepositoryRecentMixin,
        MaktabaRepositoryDownloadedListMixin,
        MaktabaRepositoryContentMixin,
        MaktabaRepositoryDownloadsMixin,
        MaktabaRepositoryDeleteDownloadMixin,
        MaktabaRepositoryFilesMixin,
        MaktabaRepositoryReadingPositionMixin,
        MaktabaRepositoryHadithMixin,
        MaktabaRepositoryTafsirMixin,
        MaktabaRepositorySettingsCacheMixin
    implements MaktabaRepository {
  // Creates repository
  MaktabaRepositoryImpl({
    required this.catalogDataSource,
    required this.remoteDataSource,
    required this.cacheDataSource,
    required this.downloadedDataSource,
    required this.settingsDataSource,
    required this.recentDataSource,
    required this.readingPositionDataSource,
    this.logger = const AppLogger(),
  });

  @override
  final MaktabaCatalogDataSource catalogDataSource;
  @override
  final MaktabaRemoteDataSource remoteDataSource;
  @override
  final MaktabaCacheDataSource cacheDataSource;
  @override
  final MaktabaDownloadedDataSource downloadedDataSource;
  @override
  final MaktabaSettingsDataSource settingsDataSource;
  @override
  final MaktabaRecentDataSource recentDataSource;
  @override
  final MaktabaReadingPositionDataSource readingPositionDataSource;
  @override
  final AppLogger logger;

  // Index and parsed content stay in memory for the session
  @override
  Future<List<BookEntity>>? catalogFuture;
  @override
  List<BookEntity>? catalogSnapshot;
  @override
  Map<String, BookEntity>? catalogById;
  @override
  List<BookEntity>? downloadedSnapshot;
  @override
  Future<List<List<PassageEntity>>>? quranFuture;
  @override
  List<List<PassageEntity>>? quranSnapshot;
  @override
  final Map<String, ParsedBookEntity> parsedBooks = {};
  @override
  final Map<String, Future<Result<ParsedBookEntity>>> contentFutures = {};
  @override
  final Map<String, Map<int, String>> tafsirCache = {};
  @override
  final Map<String, List<PassageEntity>> hadithCache = {};
}

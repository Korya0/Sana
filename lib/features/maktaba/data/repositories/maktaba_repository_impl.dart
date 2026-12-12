import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_bookmark_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_bookmarks.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_content.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_files.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_hadith.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_index.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_reading_position.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_recent.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_search.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_settings.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

/// One repository behind the whole library, assembled from per-concern mixins
/// (index, search, recent, content, position, hadith, settings, bookmarks).
/// Each mixin owns one boundary of the feature, so no file grows past the
/// project's size ceiling.
class MaktabaRepositoryImpl
    with
        MaktabaRepositoryIndexMixin,
        MaktabaRepositorySearchMixin,
        MaktabaRepositoryRecentMixin,
        MaktabaRepositoryContentMixin,
        MaktabaRepositoryFilesMixin,
        MaktabaRepositoryReadingPositionMixin,
        MaktabaRepositoryHadithMixin,
        MaktabaRepositorySettingsMixin,
        MaktabaRepositoryBookmarksMixin
    implements MaktabaRepository {
  // Creates repository
  MaktabaRepositoryImpl({
    required this.catalogDataSource,
    required this.remoteDataSource,
    required this.settingsDataSource,
    required this.recentDataSource,
    required this.readingPositionDataSource,
    required this.bookmarkDataSource,
    this.logger = const AppLogger(),
  });

  @override
  final MaktabaCatalogDataSource catalogDataSource;
  @override
  final MaktabaRemoteDataSource remoteDataSource;
  @override
  final MaktabaSettingsDataSource settingsDataSource;
  @override
  final MaktabaRecentDataSource recentDataSource;
  @override
  final MaktabaReadingPositionDataSource readingPositionDataSource;
  @override
  final MaktabaBookmarkDataSource bookmarkDataSource;
  @override
  final AppLogger logger;

  // The index and parsed texts stay in memory for the session only; nothing
  // is written to the device.
  @override
  Future<List<BookEntity>>? catalogFuture;
  @override
  List<BookEntity>? catalogSnapshot;
  @override
  Map<String, BookEntity>? catalogById;
  @override
  List<BookEntity>? recentSnapshot;
  @override
  List<MaktabaBookmarkEntity>? bookmarksCache;
  @override
  final Map<String, ParsedBookEntity> parsedBooks = {};
  @override
  final Map<String, Future<Result<ParsedBookEntity>>> contentFutures = {};
  @override
  final Map<String, List<PassageEntity>> hadithCache = {};
}

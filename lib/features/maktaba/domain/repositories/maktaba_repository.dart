import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

abstract interface class MaktabaRepository {
  // Loads the category list with live counts
  Future<Result<List<MaktabaCategoryEntity>>> getCategories();

  // Loads the books of one category
  Future<Result<List<BookEntity>>> getBooks(String categoryKey);

  // Searches the whole index by title or author
  Future<Result<List<BookEntity>>> searchBooks(String query);

  // Resolves one book by its stable id
  Future<Result<BookEntity>> findBook(String id);

  // Already-resolved book from this session, or null before the index loads.
  // Synchronous, so a details page can render its first frame from local data.
  BookEntity? bookSnapshot(String id);

  // Most recently opened books, newest first
  Future<Result<List<BookEntity>>> getRecentBooks();

  // Books whose text is saved on the device, newest download first
  Future<Result<List<BookEntity>>> getDownloadedBooks();

  // Downloaded books resolved this session, or null before the book index is
  // loaded. Synchronous, so «كتبي» can show the saved list on its first frame.
  List<BookEntity>? downloadedBooksSnapshot();

  // Records a book as opened, moving it to the front of the recent list
  Future<Result<void>> markBookOpened(String id);

  // Reads and parses a full OpenITI book: the saved text when it exists,
  // otherwise a fresh online fetch that is not stored on the device
  Future<Result<ParsedBookEntity>> getBookContent(BookEntity book);

  // Parsed content already held in memory this session, or null. Used to
  // restore a downloaded book without a loading frame.
  ParsedBookEntity? bookContentSnapshot(BookEntity book);

  // Downloads and saves an OpenITI book for offline reading
  Future<Result<void>> downloadBook(BookEntity book);

  // Whether the text of an OpenITI book is saved on the device
  Future<Result<bool>> isBookDownloaded(BookEntity book);

  // Synchronous download check from the saved id list, for the first frame
  bool isBookDownloadedSnapshot(BookEntity book);

  // Removes the saved text of one book, leaving the rest of the cache
  Future<Result<void>> deleteBookDownload(BookEntity book);

  // Last reading position of a book, or null when it was never opened
  Future<Result<MaktabaReadingPositionEntity?>> getReadingPosition(
    String key,
  );

  // Synchronous reading position, for the first frame of a local screen
  MaktabaReadingPositionEntity? readingPositionSnapshot(String key);

  // Persists the reading position of one book
  Future<Result<void>> saveReadingPosition(
    String key,
    MaktabaReadingPositionEntity position,
  );

  // Lists the sections of a hadith collection
  Future<Result<List<HadithSectionEntity>>> getHadithSections(BookEntity book);

  // Static hadith section list, available without I/O
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book);

  // Downloads and parses one hadith section
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number,
  );

  // Parsed hadith section already held in memory, or null
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number);

  // Downloads and parses one tafsir surah
  Future<Result<Map<int, String>>> getTafsirSurah(String slug, int surah);

  // Parsed tafsir already held in memory, or null
  Map<int, String>? tafsirSurahSnapshot(String slug, int surah);

  // Loads one Quran surah as supporting data for a tafsir
  Future<Result<List<PassageEntity>>> getQuranSurah(int number);

  // Parsed Quran surah already held in memory, or null
  List<PassageEntity>? quranSurahSnapshot(int number);

  // Reads the saved library settings
  Future<Result<MaktabaSettingsEntity>> getSettings();

  // Persists the library settings
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings);

  // Total size of the downloaded texts in megabytes
  Future<Result<double>> getCacheSizeMegabytes();

  // Deletes every downloaded text
  Future<Result<void>> clearCache();
}

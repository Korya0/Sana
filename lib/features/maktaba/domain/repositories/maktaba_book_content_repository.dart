import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';

abstract class MaktabaBookContentRepository {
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
}

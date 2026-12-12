import 'package:dio/dio.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';

abstract class MaktabaBookContentRepository {
  // Fetches and parses a full OpenITI book. Nothing is stored on the device,
  // and the token cancels the fetch when the reader closes.
  Future<Result<ParsedBookEntity>> getBookContent(
    BookEntity book, {
    CancelToken? cancelToken,
  });

  // Parsed content already held in memory this session, or null
  ParsedBookEntity? bookContentSnapshot(BookEntity book);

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

import 'package:dio/dio.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaBookContentUseCase {
  // Creates use case
  GetMaktabaBookContentUseCase(this._repository);

  final MaktabaRepository _repository;

  // Fetches and parses the whole text of an OpenITI book
  Future<Result<ParsedBookEntity>> call(
    BookEntity book, {
    CancelToken? cancelToken,
  }) => _repository.getBookContent(book, cancelToken: cancelToken);

  // Parsed content already in memory, or null
  ParsedBookEntity? snapshot(BookEntity book) =>
      _repository.bookContentSnapshot(book);
}

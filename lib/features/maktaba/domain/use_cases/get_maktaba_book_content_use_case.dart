import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaBookContentUseCase {
  // Creates use case
  GetMaktabaBookContentUseCase(this._repository);

  final MaktabaRepository _repository;

  // Downloads and parses a full book
  Future<Result<ParsedBookEntity>> call(BookEntity book) =>
      _repository.getBookContent(book);

  // Parsed content already in memory, or null when it must still be read
  ParsedBookEntity? snapshot(BookEntity book) =>
      _repository.bookContentSnapshot(book);
}

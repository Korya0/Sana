import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class SearchMaktabaBooksUseCase {
  // Creates use case
  SearchMaktabaBooksUseCase(this._repository);

  final MaktabaRepository _repository;

  // Searches the index by title or author
  Future<Result<List<BookEntity>>> call(String query) =>
      _repository.searchBooks(query);
}

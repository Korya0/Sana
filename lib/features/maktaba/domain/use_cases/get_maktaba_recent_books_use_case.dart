import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaRecentBooksUseCase {
  // Creates use case
  GetMaktabaRecentBooksUseCase(this._repository);

  final MaktabaRepository _repository;

  // Loads the most recently opened books, newest first
  Future<Result<List<BookEntity>>> call() => _repository.getRecentBooks();
}

import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaBooksUseCase {
  // Creates use case
  GetMaktabaBooksUseCase(this._repository);

  final MaktabaRepository _repository;

  // Loads the books of one category, or the whole catalog when it is null
  Future<Result<List<BookEntity>>> call({String? categoryKey}) =>
      _repository.getBooks(categoryKey: categoryKey);
}

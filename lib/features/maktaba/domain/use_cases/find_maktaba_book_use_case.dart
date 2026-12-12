import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class FindMaktabaBookUseCase {
  // Creates use case
  FindMaktabaBookUseCase(this._repository);

  final MaktabaRepository _repository;

  // Resolves a book by id
  Future<Result<BookEntity>> call(String id) => _repository.findBook(id);

  // Already-resolved book from this session, or null
  BookEntity? snapshot(String id) => _repository.bookSnapshot(id);
}

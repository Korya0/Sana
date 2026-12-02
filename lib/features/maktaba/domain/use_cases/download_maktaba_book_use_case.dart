import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class DownloadMaktabaBookUseCase {
  // Creates use case
  DownloadMaktabaBookUseCase(this._repository);

  final MaktabaRepository _repository;

  // Downloads and saves the book for offline reading
  Future<Result<void>> call(BookEntity book) => _repository.downloadBook(book);
}

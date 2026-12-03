import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaDownloadedBooksUseCase {
  // Creates use case
  GetMaktabaDownloadedBooksUseCase(this._repository);

  final MaktabaRepository _repository;

  // Loads every book whose text is saved on the device, newest first
  Future<Result<List<BookEntity>>> call() => _repository.getDownloadedBooks();

  // Already-resolved downloaded books, or null before the index is loaded.
  // Used to open «كتبي» with its list in place instead of an empty frame.
  List<BookEntity>? snapshot() => _repository.downloadedBooksSnapshot();
}

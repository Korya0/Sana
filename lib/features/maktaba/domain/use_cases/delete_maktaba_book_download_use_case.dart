import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class DeleteMaktabaBookDownloadUseCase {
  // Creates use case
  DeleteMaktabaBookDownloadUseCase(this._repository);

  final MaktabaRepository _repository;

  // Removes the saved text of one book
  Future<Result<void>> call(BookEntity book) =>
      _repository.deleteBookDownload(book);
}

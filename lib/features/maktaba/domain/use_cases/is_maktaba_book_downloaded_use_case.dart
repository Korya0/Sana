import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class IsMaktabaBookDownloadedUseCase {
  // Creates use case
  IsMaktabaBookDownloadedUseCase(this._repository);

  final MaktabaRepository _repository;

  // Whether the book text is saved on the device
  Future<Result<bool>> call(BookEntity book) =>
      _repository.isBookDownloaded(book);

  // Synchronous download state from the saved id list
  bool snapshot(BookEntity book) => _repository.isBookDownloadedSnapshot(book);
}

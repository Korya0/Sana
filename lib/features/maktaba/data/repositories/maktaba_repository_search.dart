import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_book_maps.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

mixin MaktabaRepositorySearchMixin {
  AppLogger get logger;
  Map<String, BookEntity>? get catalogById;

  // Implemented by the index mixin.
  Future<List<BookEntity>> catalog();

  // Resolves one book by its stable id
  Future<Result<BookEntity>> findBook(String id) async {
    try {
      final book = await bookById(id);
      if (book != null) return Result.success(book);
      return const Result.failure(
        GeneralFailure(message: AppStrings.maktabaNoBooks),
      );
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: findBook failed for $id',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Resolves a book without I/O once the index or a static source is ready.
  // Hadith books never need the index, so they are always instant.
  BookEntity? bookSnapshot(String id) {
    for (final source in maktabaHadithSources) {
      if (source.edition == id) return hadithSourceBook(source);
    }
    return catalogById?[id];
  }

  // Shared lookup for findBook and the started list: sources first, then the
  // bundled index; null when the id no longer resolves.
  Future<BookEntity?> bookById(String id) async {
    final snapshot = bookSnapshot(id);
    if (snapshot != null) return snapshot;
    final loaded = await catalog();
    for (final book in loaded) {
      if (book.id == id) return book;
    }
    return null;
  }
}

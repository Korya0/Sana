import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';

abstract class MaktabaBookRepository {
  // Loads the category list with live counts
  Future<Result<List<MaktabaCategoryEntity>>> getCategories();

  // Loads the books of one category, or the whole catalog when it is null
  Future<Result<List<BookEntity>>> getBooks({String? categoryKey});

  // Resolves one book by its stable id
  Future<Result<BookEntity>> findBook(String id);

  // Already-resolved book from this session, or null before the index loads.
  BookEntity? bookSnapshot(String id);

  // Books the user started, newest first
  Future<Result<List<BookEntity>>> getRecentBooks();

  // Resolves the started books synchronously when they are already in memory
  List<BookEntity>? recentBooksSnapshot();

  // Records a book as started, moving it to the front of the list
  Future<Result<void>> markBookOpened(String id);

  // Forgets a started book without touching its saved reading position
  Future<Result<void>> removeRecentBook(String id);
}

import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';

abstract class MaktabaBookRepository {
  // Loads the category list with live counts
  Future<Result<List<MaktabaCategoryEntity>>> getCategories();

  // Loads the books of one category
  Future<Result<List<BookEntity>>> getBooks(String categoryKey);

  // Searches the whole index by title or author
  Future<Result<List<BookEntity>>> searchBooks(String query);

  // Resolves one book by its stable id
  Future<Result<BookEntity>> findBook(String id);

  // Already-resolved book from this session, or null before the index loads.
  // Synchronous, so a details page can render its first frame from local data.
  BookEntity? bookSnapshot(String id);

  // Most recently opened books, newest first
  Future<Result<List<BookEntity>>> getRecentBooks();

  // Books whose text is saved on the device, newest download first
  Future<Result<List<BookEntity>>> getDownloadedBooks();

  // Downloaded books resolved this session, or null before the book index is
  // loaded. Synchronous, so «كتبي» can show the saved list on its first frame.
  List<BookEntity>? downloadedBooksSnapshot();

  // Records a book as opened, moving it to the front of the recent list
  Future<Result<void>> markBookOpened(String id);
}

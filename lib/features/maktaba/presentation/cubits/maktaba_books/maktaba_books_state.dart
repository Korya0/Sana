import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_sort.dart';

sealed class MaktabaBooksState {
  // Creates state
  const MaktabaBooksState();
}

class MaktabaBooksInitial extends MaktabaBooksState {}

class MaktabaBooksLoading extends MaktabaBooksState {}

class MaktabaBooksLoaded extends MaktabaBooksState {
  // Creates state
  const MaktabaBooksLoaded({
    required this.books,
    required this.totalBooks,
    required this.query,
    required this.sort,
  });

  /// The filtered and sorted list shown on screen.
  final List<BookEntity> books;

  /// The number of books in the category before filtering.
  final int totalBooks;
  final String query;
  final MaktabaBookSort sort;
}

class MaktabaBooksError extends MaktabaBooksState {
  // Creates state
  const MaktabaBooksError(this.message);

  final String message;
}

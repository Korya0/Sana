import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';

sealed class MaktabaHomeState {
  // Creates state
  const MaktabaHomeState();
}

class MaktabaHomeInitial extends MaktabaHomeState {}

class MaktabaHomeLoading extends MaktabaHomeState {}

class MaktabaHomeLoaded extends MaktabaHomeState {
  // Creates state
  const MaktabaHomeLoaded({
    required this.categories,
    required this.totalBooks,
    this.recentBooks = const <BookEntity>[],
  });

  final List<MaktabaCategoryEntity> categories;
  final int totalBooks;

  // Most recently opened books, newest first; empty hides the home row
  final List<BookEntity> recentBooks;
}

class MaktabaHomeError extends MaktabaHomeState {
  // Creates state
  const MaktabaHomeError(this.message);

  final String message;
}

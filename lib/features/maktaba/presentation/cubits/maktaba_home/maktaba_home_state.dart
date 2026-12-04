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
    this.showTotalCard = true,
  });

  final List<MaktabaCategoryEntity> categories;
  final int totalBooks;

  // Most recently opened books, newest first; empty hides the home row
  final List<BookEntity> recentBooks;

  // The total-books card can be removed permanently; false keeps it hidden
  final bool showTotalCard;
}

class MaktabaHomeError extends MaktabaHomeState {
  // Creates state
  const MaktabaHomeError(this.message);

  final String message;
}

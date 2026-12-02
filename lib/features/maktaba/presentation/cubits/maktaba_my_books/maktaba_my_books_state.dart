import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

sealed class MaktabaMyBooksState {
  // Creates state
  const MaktabaMyBooksState();
}

class MaktabaMyBooksInitial extends MaktabaMyBooksState {}

class MaktabaMyBooksLoading extends MaktabaMyBooksState {}

class MaktabaMyBooksLoaded extends MaktabaMyBooksState {
  // Creates state
  const MaktabaMyBooksLoaded(this.books);

  // Books whose text is saved on the device, newest download first
  final List<BookEntity> books;
}

class MaktabaMyBooksError extends MaktabaMyBooksState {
  // Creates state
  const MaktabaMyBooksError(this.message);

  final String message;
}

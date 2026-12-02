import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

sealed class MaktabaSearchState {
  // Creates state
  const MaktabaSearchState();
}

class MaktabaSearchInitial extends MaktabaSearchState {}

class MaktabaSearchLoading extends MaktabaSearchState {}

class MaktabaSearchLoaded extends MaktabaSearchState {
  // Creates state
  const MaktabaSearchLoaded({required this.results, required this.query});

  final List<BookEntity> results;
  final String query;
}

class MaktabaSearchEmpty extends MaktabaSearchState {
  // Creates state
  const MaktabaSearchEmpty(this.query);

  final String query;
}

class MaktabaSearchError extends MaktabaSearchState {
  // Creates state
  const MaktabaSearchError(this.message);

  final String message;
}

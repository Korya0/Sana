import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_entry.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_filter.dart';

sealed class MaktabaBooksState {
  const MaktabaBooksState();
}

class MaktabaBooksLoading extends MaktabaBooksState {
  const MaktabaBooksLoading();
}

class MaktabaBooksLoaded extends MaktabaBooksState {
  const MaktabaBooksLoaded({
    required this.categories,
    required this.entries,
    required this.filter,
    required this.query,
  });

  /// Category counts, used by the filter chips.
  final List<MaktabaCategoryEntity> categories;

  /// Books of the selected filter, already searched.
  final List<MaktabaBookEntry> entries;
  final MaktabaBooksFilter filter;
  final String query;

  bool get isSearching => query.trim().isNotEmpty;
}

class MaktabaBooksError extends MaktabaBooksState {
  const MaktabaBooksError(this.message);

  final String message;
}

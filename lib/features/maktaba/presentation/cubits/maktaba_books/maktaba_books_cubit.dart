import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_sort.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';

class MaktabaBooksCubit extends Cubit<MaktabaBooksState> {
  // Creates cubit
  MaktabaBooksCubit(this._getBooksUseCase) : super(MaktabaBooksInitial());

  final GetMaktabaBooksUseCase _getBooksUseCase;

  List<BookEntity> _allBooks = const [];
  String _query = '';
  MaktabaBookSort _sort = MaktabaBookSort.original;

  // Loads the books of one category
  Future<void> load(String categoryKey) async {
    if (isClosed) return;
    emit(MaktabaBooksLoading());
    final result = await _getBooksUseCase(categoryKey);
    if (isClosed) return;
    switch (result) {
      case Success(data: final books):
        _allBooks = books;
        _emitLoaded();
      case FailureResult(:final failure):
        emit(MaktabaBooksError(failure.message));
    }
  }

  // Filters the loaded books live
  void setQuery(String query) {
    if (state is! MaktabaBooksLoaded) return;
    _query = query;
    _emitLoaded();
  }

  // Changes the sort order
  void setSort(MaktabaBookSort sort) {
    if (state is! MaktabaBooksLoaded) return;
    _sort = sort;
    _emitLoaded();
  }

  // Rebuilds the visible list from the current filter and sort
  void _emitLoaded() {
    final tokens = maktabaSearchTokens(_query);
    final visible = _allBooks
        .where((book) => matchesAllMaktabaTokens(book.normalized, tokens))
        .toList();
    switch (_sort) {
      case MaktabaBookSort.original:
        break;
      case MaktabaBookSort.title:
        visible.sort((a, b) => a.title.compareTo(b.title));
      case MaktabaBookSort.authorDeath:
        visible.sort((a, b) {
          final left = a.authorDeathYear == 0 ? 1 << 30 : a.authorDeathYear;
          final right = b.authorDeathYear == 0 ? 1 << 30 : b.authorDeathYear;
          return left.compareTo(right);
        });
    }
    if (isClosed) return;
    emit(
      MaktabaBooksLoaded(
        books: visible,
        totalBooks: _allBooks.length,
        query: _query,
        sort: _sort,
      ),
    );
  }
}

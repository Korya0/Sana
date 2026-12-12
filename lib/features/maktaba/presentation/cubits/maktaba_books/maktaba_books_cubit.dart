import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_entry.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_filter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';

/// The one screen's cubit: it holds the category counts, the started books, the
/// books of the selected filter and the search scoped to that selection.
class MaktabaBooksCubit extends Cubit<MaktabaBooksState> {
  MaktabaBooksCubit(
    this._getCategoriesUseCase,
    this._getBooksUseCase,
    this._getRecentBooksUseCase,
    this._getReadingPositionUseCase,
  ) : super(const MaktabaBooksLoading());

  final GetMaktabaCategoriesUseCase _getCategoriesUseCase;
  final GetMaktabaBooksUseCase _getBooksUseCase;
  final GetMaktabaRecentBooksUseCase _getRecentBooksUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;

  var _filter = const MaktabaBooksFilter.started();
  var _query = '';
  var _categories = const <MaktabaCategoryEntity>[];
  var _started = const <MaktabaBookEntry>[];
  var _books = const <MaktabaBookEntry>[];
  var _loadedKey = '';

  // Loads the counts, the started books and the current selection
  Future<void> load() async {
    if (isClosed) return;
    if (state is! MaktabaBooksLoaded) emit(const MaktabaBooksLoading());

    final categoriesResult = await _getCategoriesUseCase();
    if (isClosed) return;
    switch (categoriesResult) {
      case Success(data: final categories):
        _categories = categories;
      case FailureResult(:final failure):
        emit(MaktabaBooksError(failure.message));
        return;
    }

    await _loadStarted();
    if (isClosed) return;
    await _loadSelection();
  }

  // Changes the selected filter and loads its books
  Future<void> select(MaktabaBooksFilter filter) async {
    if (isClosed || filter == _filter) return;
    _filter = filter;
    _query = '';
    _loadedKey = '';
    await _loadSelection();
  }

  // Filters the loaded selection by title or author
  void search(String query) {
    if (isClosed) return;
    _query = query;
    _emitLoaded();
  }

  // Retries whatever failed
  Future<void> retry() => load();

  // Started books with their reading progress
  Future<void> _loadStarted() async {
    final result = await _getRecentBooksUseCase();
    if (isClosed) return;
    _started = switch (result) {
      Success(data: final books) => _entriesOf(books),
      FailureResult() => const <MaktabaBookEntry>[],
    };
  }

  // Books of the selected filter, fetched once per selection
  Future<void> _loadSelection() async {
    if (_filter.isStarted) {
      _books = _started;
      _loadedKey = _filter.key;
      _emitLoaded();
      return;
    }
    final result = await _getBooksUseCase(categoryKey: _filter.categoryKey);
    if (isClosed) return;
    switch (result) {
      case Success(data: final books):
        _books = _entriesOf(books);
        _loadedKey = _filter.key;
        _emitLoaded();
      case FailureResult(:final failure):
        emit(MaktabaBooksError(failure.message));
    }
  }

  // Rebuilds the visible rows from the selection and the query
  void _emitLoaded() {
    if (isClosed) return;
    final tokens = maktabaSearchTokens(_query);
    final entries = tokens.isEmpty
        ? _books
        : _books
              .where(
                (entry) =>
                    matchesAllMaktabaTokens(entry.book.normalized, tokens),
              )
              .toList();
    emit(
      MaktabaBooksLoaded(
        categories: _categories,
        entries: entries,
        filter: _filter,
        query: _query,
      ),
    );
  }

  // Adds the saved reading progress of each book
  List<MaktabaBookEntry> _entriesOf(List<BookEntity> books) =>
      <MaktabaBookEntry>[
        for (final book in books)
          MaktabaBookEntry(book: book, progress: _progressOf(book)),
      ];

  double _progressOf(BookEntity book) {
    final MaktabaReadingPositionEntity? position = _getReadingPositionUseCase
        .snapshot(book.readingPositionKey);
    return position?.progress ?? 0;
  }

  /// True when the current selection still has to be fetched.
  bool get needsSelectionLoad => _loadedKey != _filter.key;
}

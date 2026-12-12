import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_recent_book_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_entry.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_state.dart';

/// Feeds the home card: the books the user started, or suggestions when none
/// was started yet. Local reads only, no network.
class MaktabaContinueReadingCubit extends Cubit<MaktabaContinueReadingState> {
  MaktabaContinueReadingCubit(
    this._getRecentBooksUseCase,
    this._getBooksUseCase,
    this._getReadingPositionUseCase,
    this._removeRecentBookUseCase,
  ) : super(const MaktabaContinueReadingLoading());

  final GetMaktabaRecentBooksUseCase _getRecentBooksUseCase;
  final GetMaktabaBooksUseCase _getBooksUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;
  final RemoveMaktabaRecentBookUseCase _removeRecentBookUseCase;

  // Loads the card content
  Future<void> load() async {
    if (isClosed) return;
    if (state is! MaktabaContinueReadingLoaded) {
      emit(const MaktabaContinueReadingLoading());
    }
    final result = await _getRecentBooksUseCase();
    if (isClosed) return;
    switch (result) {
      case Success(data: final books):
        final started = _entriesOf(books);
        if (started.isEmpty) {
          final suggestions = await _loadSuggestions();
          if (isClosed) return;
          emit(
            MaktabaContinueReadingLoaded(
              started: const [],
              suggestions: suggestions,
            ),
          );
          return;
        }
        emit(
          MaktabaContinueReadingLoaded(
            started: started,
            suggestions: const [],
          ),
        );
      case FailureResult(:final failure):
        emit(MaktabaContinueReadingError(failure.message));
    }
  }

  // Removes a book from the started list after the user confirms
  Future<bool> remove(String bookId) async {
    final result = await _removeRecentBookUseCase(bookId);
    if (isClosed) return false;
    if (result is FailureResult<void>) return false;
    await load();
    return !isClosed;
  }

  // Suggestions come from the hadith collections, which are recognizable
  // starting points and need no network.
  Future<List<MaktabaBookEntry>> _loadSuggestions() async {
    final result = await _getBooksUseCase(categoryKey: 'hadith');
    if (isClosed) return const [];
    return switch (result) {
      Success(data: final books) => _entriesOf(
        books.take(AppConstants.maktabaHomeCardBooksLimit).toList(),
      ),
      FailureResult() => const <MaktabaBookEntry>[],
    };
  }

  List<MaktabaBookEntry> _entriesOf(List<BookEntity> books) =>
      <MaktabaBookEntry>[
        for (final book in books.take(AppConstants.maktabaHomeCardBooksLimit))
          MaktabaBookEntry(
            book: book,
            progress:
                _getReadingPositionUseCase
                    .snapshot(book.readingPositionKey)
                    ?.progress ??
                0,
          ),
      ];
}

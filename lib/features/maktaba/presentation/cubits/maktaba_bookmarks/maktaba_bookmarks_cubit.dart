import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_state.dart';

/// Feeds the «فواصل» sheet: the last read place and every saved bookmark,
/// grouped by book. Opened from the home card and from the reader toolbar.
class MaktabaBookmarksCubit extends Cubit<MaktabaBookmarksState> {
  MaktabaBookmarksCubit(
    this._getBookmarksUseCase,
    this._removeBookmarkUseCase,
    this._getRecentBooksUseCase,
    this._getReadingPositionUseCase,
  ) : super(const MaktabaBookmarksLoading());

  final GetMaktabaBookmarksUseCase _getBookmarksUseCase;
  final RemoveMaktabaBookmarkUseCase _removeBookmarkUseCase;
  final GetMaktabaRecentBooksUseCase _getRecentBooksUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;

  // Loads the resume card and the groups
  Future<void> load() async {
    if (isClosed) return;
    if (state is! MaktabaBookmarksLoaded) {
      emit(const MaktabaBookmarksLoading());
    }
    final result = await _getBookmarksUseCase();
    if (isClosed) return;
    switch (result) {
      case FailureResult(:final failure):
        emit(MaktabaBookmarksError(failure.message));
      case Success(data: final bookmarks):
        final recent = await _recentBooks();
        if (isClosed) return;
        emit(
          MaktabaBookmarksLoaded(
            resume: _resumeOf(recent),
            groups: _groupsOf(bookmarks, recent),
          ),
        );
    }
  }

  // Removes one bookmark
  Future<bool> remove(MaktabaBookmarkEntity bookmark) async {
    final result = await _removeBookmarkUseCase(bookmark.key);
    if (isClosed || result is FailureResult<void>) return false;
    await load();
    return !isClosed;
  }

  Future<List<BookEntity>> _recentBooks() async {
    final result = await _getRecentBooksUseCase();
    if (isClosed) return const [];
    return switch (result) {
      Success(data: final books) => books,
      FailureResult() => const <BookEntity>[],
    };
  }

  // The last read place is the most recently started book that still has a
  // saved position; the started list is already newest first, so no reading
  // time has to be stored to find it.
  MaktabaResumeEntry? _resumeOf(List<BookEntity> recent) {
    for (final book in recent) {
      final MaktabaReadingPositionEntity? position = _getReadingPositionUseCase
          .snapshot(book.readingPositionKey);
      if (position == null) continue;
      return MaktabaResumeEntry(book: book, position: position);
    }
    return null;
  }

  // Groups follow the started order, then any book that only has bookmarks
  List<MaktabaBookmarkGroup> _groupsOf(
    List<MaktabaBookmarkEntity> bookmarks,
    List<BookEntity> recent,
  ) {
    final byBook = <String, List<MaktabaBookmarkEntity>>{};
    for (final bookmark in bookmarks) {
      (byBook[bookmark.bookId] ??= <MaktabaBookmarkEntity>[]).add(bookmark);
    }
    final orderedIds = <String>[
      for (final book in recent)
        if (byBook.containsKey(book.id)) book.id,
      for (final id in byBook.keys)
        if (!recent.any((book) => book.id == id)) id,
    ];
    return <MaktabaBookmarkGroup>[
      for (final id in orderedIds)
        MaktabaBookmarkGroup(
          bookId: id,
          bookTitle: byBook[id]!.first.bookTitle,
          bookmarks: byBook[id]!,
        ),
    ];
  }
}

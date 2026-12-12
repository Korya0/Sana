import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

/// The bookmarks of the open book: any page can be marked, unmarked and marked
/// again, and the list stays in step with the stored ones.
mixin MaktabaReaderBookmarksMixin on Cubit<MaktabaReaderState> {
  BookEntity? get book;
  String? get section;
  int? get hadithSection;
  GetMaktabaBookmarksUseCase get getBookmarksUseCase;
  SaveMaktabaBookmarkUseCase get saveBookmarkUseCase;
  RemoveMaktabaBookmarkUseCase get removeBookmarkUseCase;

  // Bookmarks of the given book, as last read from storage
  List<MaktabaBookmarkEntity> bookmarksOf(BookEntity book) {
    final current = state;
    if (current is! MaktabaReaderLoaded) return const [];
    return current.bookmarks
        .where((bookmark) => bookmark.bookId == book.id)
        .toList();
  }

  // Reloads the bookmarks of the open book
  Future<void> loadBookmarks() async {
    final currentBook = book;
    if (currentBook == null) return;
    final result = await getBookmarksUseCase();
    if (isClosed) return;
    final bookmarks = switch (result) {
      Success(data: final all) =>
        all.where((bookmark) => bookmark.bookId == currentBook.id).toList(),
      FailureResult() => const <MaktabaBookmarkEntity>[],
    };
    final current = state;
    if (current is MaktabaReaderLoaded) {
      emit(current.copyWith(bookmarks: bookmarks));
    }
  }

  // True when the page at [offset] is already marked
  bool isBookmarked(double offset) {
    final current = state;
    if (current is! MaktabaReaderLoaded) return false;
    return current.bookmarks.any(
      (bookmark) => (bookmark.offset - offset).abs() < 0.5,
    );
  }

  // Marks or unmarks the page shown at [offset]
  Future<bool> toggleBookmark({
    required int pageNumber,
    required double offset,
  }) async {
    final current = state;
    if (current is! MaktabaReaderLoaded) return false;
    final marked = current.bookmarks.where(
      (bookmark) => (bookmark.offset - offset).abs() < 0.5,
    );
    final result = marked.isEmpty
        ? await saveBookmarkUseCase(
            MaktabaBookmarkEntity(
              bookId: current.book.id,
              bookTitle: current.book.title,
              pageNumber: pageNumber,
              offset: offset,
              section: section,
              sectionNumber: hadithSection,
            ),
          )
        : await removeBookmarkUseCase(marked.first.key);
    if (isClosed || result is FailureResult<void>) return false;
    await loadBookmarks();
    return !isClosed;
  }
}

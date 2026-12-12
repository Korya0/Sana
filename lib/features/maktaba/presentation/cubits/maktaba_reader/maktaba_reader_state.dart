import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';

sealed class MaktabaReaderState {
  const MaktabaReaderState();
}

class MaktabaReaderLoading extends MaktabaReaderState {
  const MaktabaReaderLoading({this.title});

  final String? title;
}

class MaktabaReaderLoaded extends MaktabaReaderState {
  const MaktabaReaderLoaded({
    required this.book,
    required this.chapters,
    required this.passages,
    required this.fontSize,
    required this.bookmarks,
    this.activeChapter,
    this.restoreOffset = 0,
  });

  final BookEntity book;

  /// The book's contents; empty when the text has no headings.
  final List<MaktabaReaderChapter> chapters;

  /// The passages to render, in reading order.
  final List<PassageEntity> passages;

  /// Reader text size in logical pixels.
  final double fontSize;

  /// Bookmarks saved for this book.
  final List<MaktabaBookmarkEntity> bookmarks;

  /// Selected chapter, or null while reading the whole book.
  final MaktabaReaderChapter? activeChapter;

  /// Character offset to restore once, right after the first frame.
  final double restoreOffset;

  MaktabaReaderLoaded copyWith({
    List<PassageEntity>? passages,
    double? fontSize,
    List<MaktabaBookmarkEntity>? bookmarks,
    MaktabaReaderChapter? activeChapter,
    bool clearActiveChapter = false,
    double? restoreOffset,
  }) => MaktabaReaderLoaded(
    book: book,
    chapters: chapters,
    passages: passages ?? this.passages,
    fontSize: fontSize ?? this.fontSize,
    bookmarks: bookmarks ?? this.bookmarks,
    activeChapter: clearActiveChapter
        ? null
        : (activeChapter ?? this.activeChapter),
    restoreOffset: restoreOffset ?? this.restoreOffset,
  );
}

class MaktabaReaderError extends MaktabaReaderState {
  const MaktabaReaderError(this.message);

  final String message;
}

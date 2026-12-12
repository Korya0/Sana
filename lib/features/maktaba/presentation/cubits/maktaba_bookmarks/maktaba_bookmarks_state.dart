import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';

/// The last place read in a started book, offered as «أكمل قراءة».
class MaktabaResumeEntry {
  const MaktabaResumeEntry({required this.book, required this.position});

  final BookEntity book;
  final MaktabaReadingPositionEntity position;
}

/// Bookmarks of one book, in the order they were marked.
class MaktabaBookmarkGroup {
  const MaktabaBookmarkGroup({
    required this.bookId,
    required this.bookTitle,
    required this.bookmarks,
  });

  final String bookId;
  final String bookTitle;
  final List<MaktabaBookmarkEntity> bookmarks;
}

sealed class MaktabaBookmarksState {
  const MaktabaBookmarksState();
}

class MaktabaBookmarksLoading extends MaktabaBookmarksState {
  const MaktabaBookmarksLoading();
}

class MaktabaBookmarksLoaded extends MaktabaBookmarksState {
  const MaktabaBookmarksLoaded({required this.groups, this.resume});

  final List<MaktabaBookmarkGroup> groups;

  /// Last read place, shown first in the sheet; null before any reading.
  final MaktabaResumeEntry? resume;

  bool get isEmpty => groups.isEmpty;
}

class MaktabaBookmarksError extends MaktabaBookmarksState {
  const MaktabaBookmarksError(this.message);

  final String message;
}

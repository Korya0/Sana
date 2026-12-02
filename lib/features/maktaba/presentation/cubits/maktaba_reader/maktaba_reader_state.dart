import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

sealed class MaktabaReaderState {
  // Creates state
  const MaktabaReaderState();
}

class MaktabaReaderInitial extends MaktabaReaderState {}

class MaktabaReaderLoading extends MaktabaReaderState {
  // Creates state
  const MaktabaReaderLoading({this.title});

  final String? title;
}

class MaktabaReaderOpenitiLoaded extends MaktabaReaderState {
  // Creates state
  const MaktabaReaderOpenitiLoaded({
    required this.book,
    required this.content,
    required this.section,
    required this.query,
    required this.passages,
    this.restoreOffset = 0,
  });

  final BookEntity book;
  final ParsedBookEntity content;

  /// Selected chapter name, or null for the whole book.
  final String? section;
  final String query;

  /// The passages to render after the section and search filters.
  final List<PassageEntity> passages;

  /// Scroll offset to restore once, right after the first frame.
  final double restoreOffset;
}

class MaktabaReaderHadithLoaded extends MaktabaReaderState {
  // Creates state
  const MaktabaReaderHadithLoaded({
    required this.book,
    required this.sections,
    required this.sectionNumber,
    required this.passages,
    this.restoreOffset = 0,
  });

  final BookEntity book;
  final List<HadithSectionEntity> sections;
  final int sectionNumber;
  final List<PassageEntity> passages;

  /// Scroll offset to restore once, right after the first frame.
  final double restoreOffset;
}

class MaktabaReaderError extends MaktabaReaderState {
  // Creates state
  const MaktabaReaderError(this.message);

  final String message;
}

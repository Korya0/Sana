import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

mixin MaktabaReaderCachedContentMixin on Cubit<MaktabaReaderState> {
  set content(ParsedBookEntity? value);
  set query(String value);
  set section(String? value);
  set sections(List<HadithSectionEntity> value);
  set hadithSection(int? value);
  GetMaktabaReadingPositionUseCase get getReadingPositionUseCase;
  GetMaktabaHadithSectionsUseCase get getHadithSectionsUseCase;
  GetMaktabaHadithSectionUseCase get getHadithSectionUseCase;

  // Implemented by the other mixins.
  void emitOpeniti({double restoreOffset = 0});
  void emitSettled(MaktabaReaderState next);

  // Shows parsed content that is already in memory with its saved position
  void showCachedOpeniti(BookEntity book, ParsedBookEntity cached) {
    content = cached;
    query = '';
    final position = getReadingPositionUseCase.snapshot(
      book.readingPositionKey,
    );
    final savedSection = position?.section;
    section =
        savedSection != null &&
            cached.sections.any((item) => item.name == savedSection)
        ? savedSection
        : null;
    emitOpeniti(restoreOffset: position?.offset ?? 0);
  }

  // Shows the saved (or first) hadith section when its parsed text is cached
  bool showCachedHadith(BookEntity book) {
    final bookSections = getHadithSectionsUseCase.snapshot(book);
    if (bookSections == null || bookSections.isEmpty) return false;
    final position = getReadingPositionUseCase.snapshot(
      book.readingPositionKey,
    );
    final saved = position?.sectionNumber;
    final resume =
        saved != null && bookSections.any((item) => item.number == saved);
    final number = resume ? saved : bookSections.first.number;
    final passages = getHadithSectionUseCase.snapshot(book, number);
    if (passages == null) return false;
    sections = bookSections;
    hadithSection = number;
    emitSettled(
      MaktabaReaderHadithLoaded(
        book: book,
        sections: bookSections,
        sectionNumber: number,
        passages: passages,
        restoreOffset: resume ? position?.offset ?? 0 : 0,
      ),
    );
    return true;
  }
}

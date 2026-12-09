import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

mixin MaktabaReaderHadithLoadMixin
    on Cubit<MaktabaReaderState>, DelayedLoadingMixin<MaktabaReaderState> {
  BookEntity? get book;
  List<HadithSectionEntity> get sections;
  set sections(List<HadithSectionEntity> value);
  set hadithSection(int? value);
  GetMaktabaHadithSectionsUseCase get getHadithSectionsUseCase;
  GetMaktabaHadithSectionUseCase get getHadithSectionUseCase;

  // Implemented by the other mixins.
  Future<MaktabaReadingPositionEntity?> fetchPosition(String key);
  Future<void> savePosition(double offset);
  void emitSettled(MaktabaReaderState next);

  // Loads the section list, then the last read section or the first one
  Future<void> loadHadith(BookEntity book) async {
    scheduleLoading(MaktabaReaderLoading(title: book.title));
    final result = await getHadithSectionsUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success(data: final loadedSections):
        sections = loadedSections;
        if (loadedSections.isEmpty) {
          emitSettled(const MaktabaReaderError(AppStrings.maktabaNoContent));
          return;
        }
        final position = await fetchPosition(book.readingPositionKey);
        if (isClosed) return;
        final saved = position?.sectionNumber;
        final resume =
            saved != null && loadedSections.any((item) => item.number == saved);
        await loadHadithSection(
          resume ? saved : loadedSections.first.number,
          restoreOffset: resume ? position?.offset ?? 0 : 0,
          showLoading: false,
        );
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Loads one hadith section. Switching between sections keeps the current
  // text on screen instead of replacing it with a loading view.
  Future<void> loadHadithSection(
    int number, {
    double restoreOffset = 0,
    bool showLoading = true,
  }) async {
    final currentBook = book;
    if (currentBook == null) return;
    if (showLoading) {
      scheduleLoading(MaktabaReaderLoading(title: currentBook.title));
    }
    final result = await getHadithSectionUseCase(currentBook, number);
    if (isClosed) return;
    switch (result) {
      case Success(data: final passages):
        hadithSection = number;
        emitSettled(
          MaktabaReaderHadithLoaded(
            book: currentBook,
            sections: sections,
            sectionNumber: number,
            passages: passages,
            restoreOffset: restoreOffset,
          ),
        );
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Selects a hadith section, starting it at the top
  Future<void> selectHadithSection(int number) async {
    if (state is! MaktabaReaderHadithLoaded) return;
    await loadHadithSection(number, showLoading: false);
    if (!isClosed) await savePosition(0);
  }
}

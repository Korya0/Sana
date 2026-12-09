import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

mixin MaktabaReaderLoadMixin
    on Cubit<MaktabaReaderState>, DelayedLoadingMixin<MaktabaReaderState> {
  String? get bookId;
  set bookId(String? value);
  BookEntity? get book;
  set book(BookEntity? value);
  List<HadithSectionEntity> get sections;
  int? get hadithSection;
  FindMaktabaBookUseCase get findBookUseCase;
  GetMaktabaBookContentUseCase get getBookContentUseCase;

  // Implemented by the other mixins.
  void showCachedOpeniti(BookEntity book, ParsedBookEntity content);
  bool showCachedHadith(BookEntity book);
  Future<void> loadOpeniti(BookEntity book);
  Future<void> loadHadith(BookEntity book);
  Future<void> loadHadithSection(int number, {bool showLoading = true});
  void emitSettled(MaktabaReaderState next);

  // Loads a book by its stable id. When the book and its parsed content are
  // already in memory, the reader shows the text synchronously, so a saved
  // book never opens on a blank or loading frame.
  Future<void> load(String id) async {
    bookId = id;
    final snapshot = findBookUseCase.snapshot(id);
    if (snapshot != null) {
      book = snapshot;
      if (snapshot.kind == BookKind.tafsir) {
        emitSettled(const MaktabaReaderError(AppStrings.maktabaTafsirBooks));
        return;
      }
      if (snapshot.kind == BookKind.openiti) {
        final content = getBookContentUseCase.snapshot(snapshot);
        if (content != null) {
          showCachedOpeniti(snapshot, content);
          return;
        }
      }
      if (snapshot.kind == BookKind.hadith && showCachedHadith(snapshot)) {
        return;
      }
    }

    scheduleLoading(const MaktabaReaderLoading());
    final result = await findBookUseCase(id);
    if (isClosed) return;
    switch (result) {
      case Success(data: final found):
        book = found;
        scheduleLoading(MaktabaReaderLoading(title: found.title));
        switch (found.kind) {
          case BookKind.openiti:
            await loadOpeniti(found);
          case BookKind.hadith:
            await loadHadith(found);
          case BookKind.tafsir:
            emitSettled(
              const MaktabaReaderError(AppStrings.maktabaTafsirBooks),
            );
        }
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Retries the failed step
  Future<void> retry() async {
    final currentBook = book;
    if (currentBook == null) {
      final id = bookId;
      if (id != null) await load(id);
      return;
    }
    switch (currentBook.kind) {
      case BookKind.openiti:
        await loadOpeniti(currentBook);
      case BookKind.hadith:
        if (sections.isEmpty) {
          await loadHadith(currentBook);
        } else {
          await loadHadithSection(hadithSection ?? sections.first.number);
        }
      case BookKind.tafsir:
        emitSettled(const MaktabaReaderError(AppStrings.maktabaTafsirBooks));
    }
  }
}

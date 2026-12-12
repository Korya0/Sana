import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

/// Loads a book's text: an OpenITI file parsed on an isolate, or one hadith
/// section, and keeps the chapter the reader is inside.
mixin MaktabaReaderContentMixin
    on Cubit<MaktabaReaderState>, DelayedLoadingMixin<MaktabaReaderState> {
  BookEntity? get book;
  set book(BookEntity? value);
  ParsedBookEntity? get content;
  set content(ParsedBookEntity? value);
  List<MaktabaReaderChapter> get chapters;
  set chapters(List<MaktabaReaderChapter> value);
  String? get section;
  set section(String? value);
  int? get hadithSection;
  set hadithSection(int? value);
  double get fontSize;
  CancelToken? get cancelToken;
  set cancelToken(CancelToken? value);
  GetMaktabaBookContentUseCase get getBookContentUseCase;
  GetMaktabaHadithSectionsUseCase get getHadithSectionsUseCase;
  GetMaktabaHadithSectionUseCase get getHadithSectionUseCase;

  // Implemented by the cubit and the bookmarks mixin.
  void emitSettled(MaktabaReaderState next);
  List<MaktabaBookmarkEntity> bookmarksOf(BookEntity book);
  Future<void> savePosition(double offset, {required double progress});

  // Loads the whole text of an OpenITI book
  Future<void> loadOpeniti(
    BookEntity book, {
    String? section,
    required double offset,
  }) async {
    final result = await getBookContentUseCase(
      book,
      cancelToken: renewCancelToken(),
    );
    if (isClosed) return;
    switch (result) {
      case Success(data: final loaded):
        content = loaded;
        chapters = <MaktabaReaderChapter>[
          for (final chapter in loaded.sections)
            if (chapter.name.isNotEmpty)
              MaktabaReaderChapter(
                title: chapter.name,
                name: chapter.name,
                count: chapter.count,
              ),
        ];
        this.section = section != null && hasChapterName(section)
            ? section
            : null;
        emitOpeniti(
          activeChapter: chapterNamed(this.section),
          restoreOffset: offset,
        );
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Loads the section list of a hadith collection, then one section
  Future<void> loadHadith(
    BookEntity book, {
    int? sectionNumber,
    required double offset,
  }) async {
    final result = await getHadithSectionsUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success(data: final sections):
        chapters = <MaktabaReaderChapter>[
          for (final item in sections)
            MaktabaReaderChapter(
              title: item.title.isEmpty ? '${item.number}' : item.title,
              number: item.number,
            ),
        ];
        if (chapters.isEmpty) {
          emitSettled(const MaktabaReaderError('No sections in this book'));
          return;
        }
        final resume = sectionNumber != null && hasSectionNumber(sectionNumber);
        await loadHadithSection(
          book,
          resume ? sectionNumber : chapters.first.number ?? 0,
          restoreOffset: offset,
        );
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Loads one hadith section
  Future<void> loadHadithSection(
    BookEntity book,
    int number, {
    required double restoreOffset,
  }) async {
    final result = await getHadithSectionUseCase(
      book,
      number,
      cancelToken: renewCancelToken(),
    );
    if (isClosed) return;
    switch (result) {
      case Success(data: final passages):
        hadithSection = number;
        emitSettled(
          MaktabaReaderLoaded(
            book: book,
            chapters: chapters,
            passages: passages,
            fontSize: fontSize,
            bookmarks: bookmarksOf(book),
            activeChapter: chapterNumbered(number),
            restoreOffset: restoreOffset,
          ),
        );
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Selects a chapter: an OpenITI chapter is already in memory, a hadith
  // section has to be fetched.
  Future<void> selectChapter(MaktabaReaderChapter chapter) async {
    final currentBook = book;
    if (currentBook == null || isClosed) return;
    switch (currentBook.kind) {
      case BookKind.openiti:
        section = chapter.name;
        emitOpeniti(activeChapter: chapter, restoreOffset: 0);
      case BookKind.hadith:
        final number = chapter.number;
        if (number == null) return;
        await loadHadithSection(currentBook, number, restoreOffset: 0);
    }
    await savePosition(0, progress: 0);
  }

  // Emits the passages of the selected chapter, or of the whole book
  void emitOpeniti({
    MaktabaReaderChapter? activeChapter,
    required double restoreOffset,
  }) {
    final currentBook = book;
    final currentContent = content;
    if (currentBook == null || currentContent == null || isClosed) return;
    final name = section;
    final passages = name == null
        ? currentContent.passages
        : currentContent.passages
              .where((item) => item.section == name)
              .toList();
    emitSettled(
      MaktabaReaderLoaded(
        book: currentBook,
        chapters: chapters,
        passages: passages,
        fontSize: fontSize,
        bookmarks: bookmarksOf(currentBook),
        activeChapter: activeChapter,
        restoreOffset: restoreOffset,
      ),
    );
  }

  bool hasChapterName(String name) =>
      chapters.any((chapter) => chapter.name == name);

  bool hasSectionNumber(int number) =>
      chapters.any((chapter) => chapter.number == number);

  MaktabaReaderChapter? chapterNamed(String? name) {
    if (name == null) return null;
    for (final chapter in chapters) {
      if (chapter.name == name) return chapter;
    }
    return null;
  }

  MaktabaReaderChapter? chapterNumbered(int number) {
    for (final chapter in chapters) {
      if (chapter.number == number) return chapter;
    }
    return null;
  }

  // A fresh token per fetch: cancelling one request must not cancel the next.
  CancelToken renewCancelToken() {
    cancelToken?.cancel();
    final token = CancelToken();
    cancelToken = token;
    return token;
  }
}

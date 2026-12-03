import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

class MaktabaReaderCubit extends Cubit<MaktabaReaderState>
    with DelayedLoadingMixin<MaktabaReaderState> {
  // Creates cubit
  MaktabaReaderCubit(
    this._findBookUseCase,
    this._getBookContentUseCase,
    this._getHadithSectionsUseCase,
    this._getHadithSectionUseCase,
    this._getReadingPositionUseCase,
    this._saveReadingPositionUseCase,
  ) : super(MaktabaReaderInitial());

  final FindMaktabaBookUseCase _findBookUseCase;
  final GetMaktabaBookContentUseCase _getBookContentUseCase;
  final GetMaktabaHadithSectionsUseCase _getHadithSectionsUseCase;
  final GetMaktabaHadithSectionUseCase _getHadithSectionUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;
  final SaveMaktabaReadingPositionUseCase _saveReadingPositionUseCase;

  String? _bookId;
  BookEntity? _book;
  ParsedBookEntity? _content;
  List<HadithSectionEntity> _sections = const [];
  String? _section;
  String _query = '';
  int? _hadithSection;

  // Loads a book by its stable id. When the book and its parsed content are
  // already in memory, the reader shows the text synchronously, so a saved
  // book never opens on a blank or loading frame.
  Future<void> load(String id) async {
    _bookId = id;
    final snapshot = _findBookUseCase.snapshot(id);
    if (snapshot != null) {
      _book = snapshot;
      if (snapshot.kind == BookKind.tafsir) {
        _emit(const MaktabaReaderError(AppStrings.maktabaTafsirBooks));
        return;
      }
      if (snapshot.kind == BookKind.openiti) {
        final content = _getBookContentUseCase.snapshot(snapshot);
        if (content != null) {
          _showCachedOpeniti(snapshot, content);
          return;
        }
      }
      if (snapshot.kind == BookKind.hadith && _showCachedHadith(snapshot)) {
        return;
      }
    }

    scheduleLoading(const MaktabaReaderLoading());
    final result = await _findBookUseCase(id);
    if (isClosed) return;
    switch (result) {
      case Success(data: final book):
        _book = book;
        scheduleLoading(MaktabaReaderLoading(title: book.title));
        switch (book.kind) {
          case BookKind.openiti:
            await _loadOpeniti(book);
          case BookKind.hadith:
            await _loadHadith(book);
          case BookKind.tafsir:
            _emit(
              const MaktabaReaderError(AppStrings.maktabaTafsirBooks),
            );
        }
      case FailureResult(:final failure):
        _emit(MaktabaReaderError(failure.message));
    }
  }

  // Shows parsed content that is already in memory with its saved position
  void _showCachedOpeniti(BookEntity book, ParsedBookEntity content) {
    _content = content;
    _query = '';
    final position = _getReadingPositionUseCase.snapshot(
      book.readingPositionKey,
    );
    final savedSection = position?.section;
    _section =
        savedSection != null &&
            content.sections.any((item) => item.name == savedSection)
        ? savedSection
        : null;
    _emitOpeniti(restoreOffset: position?.offset ?? 0);
  }

  // Shows the saved (or first) hadith section when its parsed text is cached
  bool _showCachedHadith(BookEntity book) {
    final sections = _getHadithSectionsUseCase.snapshot(book);
    if (sections == null || sections.isEmpty) return false;
    final position = _getReadingPositionUseCase.snapshot(
      book.readingPositionKey,
    );
    final saved = position?.sectionNumber;
    final resume =
        saved != null && sections.any((item) => item.number == saved);
    final number = resume ? saved : sections.first.number;
    final passages = _getHadithSectionUseCase.snapshot(book, number);
    if (passages == null) return false;
    _sections = sections;
    _hadithSection = number;
    _emit(
      MaktabaReaderHadithLoaded(
        book: book,
        sections: sections,
        sectionNumber: number,
        passages: passages,
        restoreOffset: resume ? position?.offset ?? 0 : 0,
      ),
    );
    return true;
  }

  // Loads the full OpenITI text
  Future<void> _loadOpeniti(BookEntity book) async {
    scheduleLoading(MaktabaReaderLoading(title: book.title));
    final result = await _getBookContentUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success(data: final content):
        _content = content;
        _query = '';
        final position = await _position(book.readingPositionKey);
        if (isClosed) return;
        // Only resume into a chapter that still exists in the text.
        final savedSection = position?.section;
        _section =
            savedSection != null &&
                content.sections.any((item) => item.name == savedSection)
            ? savedSection
            : null;
        _emitOpeniti(restoreOffset: position?.offset ?? 0);
      case FailureResult(:final failure):
        _emit(MaktabaReaderError(failure.message));
    }
  }

  // Loads the section list, then the last read section or the first one
  Future<void> _loadHadith(BookEntity book) async {
    scheduleLoading(MaktabaReaderLoading(title: book.title));
    final result = await _getHadithSectionsUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success(data: final sections):
        _sections = sections;
        if (sections.isEmpty) {
          _emit(const MaktabaReaderError(AppStrings.maktabaNoContent));
          return;
        }
        final position = await _position(book.readingPositionKey);
        if (isClosed) return;
        final saved = position?.sectionNumber;
        final resume =
            saved != null &&
            sections.any(
              (item) => item.number == saved,
            );
        await _loadHadithSection(
          resume ? saved : sections.first.number,
          restoreOffset: resume ? position?.offset ?? 0 : 0,
          showLoading: false,
        );
      case FailureResult(:final failure):
        _emit(MaktabaReaderError(failure.message));
    }
  }

  // Loads one hadith section. Switching between sections keeps the current
  // text on screen instead of replacing it with a loading view.
  Future<void> _loadHadithSection(
    int number, {
    double restoreOffset = 0,
    bool showLoading = true,
  }) async {
    final book = _book;
    if (book == null) return;
    if (showLoading) {
      scheduleLoading(MaktabaReaderLoading(title: book.title));
    }
    final result = await _getHadithSectionUseCase(book, number);
    if (isClosed) return;
    switch (result) {
      case Success(data: final passages):
        _hadithSection = number;
        _emit(
          MaktabaReaderHadithLoaded(
            book: book,
            sections: _sections,
            sectionNumber: number,
            passages: passages,
            restoreOffset: restoreOffset,
          ),
        );
      case FailureResult(:final failure):
        _emit(MaktabaReaderError(failure.message));
    }
  }

  // Selects a hadith section, starting it at the top
  Future<void> selectHadithSection(int number) async {
    if (state is! MaktabaReaderHadithLoaded) return;
    await _loadHadithSection(number, showLoading: false);
    if (!isClosed) await savePosition(0);
  }

  // Selects a chapter, or null for the whole book
  void selectSection(String? section) {
    if (state is! MaktabaReaderOpenitiLoaded) return;
    _section = section;
    _emitOpeniti();
    unawaited(savePosition(0));
  }

  // Searches inside the book
  void search(String query) {
    if (state is! MaktabaReaderOpenitiLoaded) return;
    _query = query;
    _emitOpeniti();
  }

  // Clears the in-book search
  void clearSearch() {
    if (state is! MaktabaReaderOpenitiLoaded) return;
    _query = '';
    _emitOpeniti();
  }

  // Retries the failed step
  Future<void> retry() async {
    final book = _book;
    if (book == null) {
      final id = _bookId;
      if (id != null) await load(id);
      return;
    }
    switch (book.kind) {
      case BookKind.openiti:
        await _loadOpeniti(book);
      case BookKind.hadith:
        if (_sections.isEmpty) {
          await _loadHadith(book);
        } else {
          await _loadHadithSection(_hadithSection ?? _sections.first.number);
        }
      case BookKind.tafsir:
        _emit(const MaktabaReaderError(AppStrings.maktabaTafsirBooks));
    }
  }

  // Rebuilds the visible OpenITI passages
  void _emitOpeniti({double restoreOffset = 0}) {
    final book = _book;
    final content = _content;
    if (book == null || content == null) return;

    var passages = content.passages;
    final section = _section;
    if (section != null) {
      passages = passages.where((item) => item.section == section).toList();
    }
    if (_query.trim().isNotEmpty) {
      final tokens = maktabaSearchTokens(_query);
      passages = passages
          .where((item) => matchesAllMaktabaTokens(item.normalized, tokens))
          .take(MaktabaConstants.passageSearchLimit)
          .toList();
    }
    if (isClosed) return;
    _emit(
      MaktabaReaderOpenitiLoaded(
        book: book,
        content: content,
        section: section,
        query: _query,
        passages: passages,
        restoreOffset: restoreOffset,
      ),
    );
  }

  // Emits a settled state and drops any pending loading timer.
  void _emit(MaktabaReaderState next) {
    cancelLoading();
    if (!isClosed) emit(next);
  }

  // Saved reading position of a book, or null when it was never opened;
  // a storage failure simply means "start from the top".
  Future<MaktabaReadingPositionEntity?> _position(String key) async {
    final result = await _getReadingPositionUseCase(key);
    return switch (result) {
      Success(data: final position) => position,
      FailureResult() => null,
    };
  }

  // Persists where the user stopped in the current section; best effort, so
  // a storage failure never interrupts reading.
  Future<void> savePosition(double offset) async {
    final book = _book;
    if (book == null) return;
    final position = switch (state) {
      MaktabaReaderOpenitiLoaded() => MaktabaReadingPositionEntity(
        section: _section,
        offset: offset,
      ),
      MaktabaReaderHadithLoaded() => MaktabaReadingPositionEntity(
        sectionNumber: _hadithSection,
        offset: offset,
      ),
      _ => null,
    };
    if (position == null) return;
    await _saveReadingPositionUseCase(book.readingPositionKey, position);
  }
}

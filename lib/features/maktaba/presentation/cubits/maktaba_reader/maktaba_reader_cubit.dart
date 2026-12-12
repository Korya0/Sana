import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_bookmarks_mixin.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_content_mixin.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settled_emit.dart';

/// The reader: it fetches the text, resumes the saved position, keeps the font
/// size and owns the bookmarks of the open book. Closing it cancels the fetch
/// it started, so a large text never keeps downloading behind a closed route.
class MaktabaReaderCubit extends Cubit<MaktabaReaderState>
    with
        DelayedLoadingMixin<MaktabaReaderState>,
        MaktabaSettledEmitMixin<MaktabaReaderState>,
        MaktabaReaderContentMixin,
        MaktabaReaderBookmarksMixin {
  MaktabaReaderCubit(
    this._findBookUseCase,
    this._getBookContentUseCase,
    this._getHadithSectionsUseCase,
    this._getHadithSectionUseCase,
    this._getReadingPositionUseCase,
    this._saveReadingPositionUseCase,
    this._getSettingsUseCase,
    this._updateSettingsUseCase,
    this._getBookmarksUseCase,
    this._saveBookmarkUseCase,
    this._removeBookmarkUseCase,
  ) : super(const MaktabaReaderLoading());

  final FindMaktabaBookUseCase _findBookUseCase;
  final GetMaktabaBookContentUseCase _getBookContentUseCase;
  final GetMaktabaHadithSectionsUseCase _getHadithSectionsUseCase;
  final GetMaktabaHadithSectionUseCase _getHadithSectionUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;
  final SaveMaktabaReadingPositionUseCase _saveReadingPositionUseCase;
  final GetMaktabaSettingsUseCase _getSettingsUseCase;
  final UpdateMaktabaSettingsUseCase _updateSettingsUseCase;
  final GetMaktabaBookmarksUseCase _getBookmarksUseCase;
  final SaveMaktabaBookmarkUseCase _saveBookmarkUseCase;
  final RemoveMaktabaBookmarkUseCase _removeBookmarkUseCase;

  FindMaktabaBookUseCase get findBookUseCase => _findBookUseCase;

  @override
  GetMaktabaBookContentUseCase get getBookContentUseCase =>
      _getBookContentUseCase;

  @override
  GetMaktabaHadithSectionsUseCase get getHadithSectionsUseCase =>
      _getHadithSectionsUseCase;

  @override
  GetMaktabaHadithSectionUseCase get getHadithSectionUseCase =>
      _getHadithSectionUseCase;

  @override
  GetMaktabaBookmarksUseCase get getBookmarksUseCase => _getBookmarksUseCase;

  @override
  SaveMaktabaBookmarkUseCase get saveBookmarkUseCase => _saveBookmarkUseCase;

  @override
  RemoveMaktabaBookmarkUseCase get removeBookmarkUseCase =>
      _removeBookmarkUseCase;

  String? _bookId;

  @override
  BookEntity? book;

  @override
  ParsedBookEntity? content;

  @override
  List<MaktabaReaderChapter> chapters = const [];

  @override
  String? section;

  @override
  int? hadithSection;

  @override
  double fontSize = MaktabaSettingsEntity.defaultReaderFontSize;

  @override
  CancelToken? cancelToken;

  // Loads a book, resuming its saved position unless a chapter or an offset
  // was named explicitly by a contents row or a bookmark.
  Future<void> load(
    String id, {
    String? section,
    int? sectionNumber,
    double? offset,
  }) async {
    _bookId = id;
    scheduleLoading(const MaktabaReaderLoading());

    final resolved = await _resolveBook(id);
    if (isClosed) return;
    if (resolved == null) return;
    book = resolved;
    scheduleLoading(MaktabaReaderLoading(title: resolved.title));

    await _loadSettings();
    if (isClosed) return;
    await loadBookmarks();
    if (isClosed) return;

    final position = _getReadingPositionUseCase.snapshot(
      resolved.readingPositionKey,
    );
    switch (resolved.kind) {
      case BookKind.openiti:
        await loadOpeniti(
          resolved,
          section: section ?? position?.section,
          offset: offset ?? position?.offset ?? 0,
        );
      case BookKind.hadith:
        await loadHadith(
          resolved,
          sectionNumber: sectionNumber ?? position?.sectionNumber,
          offset: offset ?? position?.offset ?? 0,
        );
    }
  }

  // Retries the last load
  Future<void> retry() async {
    final id = _bookId;
    if (id == null) return;
    await load(id);
  }

  // Saves where the user stopped, so the next open resumes there
  @override
  Future<void> savePosition(double offset, {required double progress}) async {
    final currentBook = book;
    if (currentBook == null || state is! MaktabaReaderLoaded) return;
    await _saveReadingPositionUseCase(
      currentBook.readingPositionKey,
      MaktabaReadingPositionEntity(
        section: section,
        sectionNumber: hadithSection,
        offset: offset,
        progress: progress.clamp(0, 1),
      ),
    );
  }

  // Applies a font size while the slider moves, without touching storage
  void previewFontSize(double value) {
    final size = MaktabaSettingsEntity.clampReaderFontSize(value);
    fontSize = size;
    final current = state;
    if (current is MaktabaReaderLoaded) {
      emit(current.copyWith(fontSize: size));
    }
  }

  // Persists the size chosen in the font sheet
  Future<bool> persistFontSize() async {
    final settings = await _getSettingsUseCase();
    if (isClosed || settings is! Success<MaktabaSettingsEntity>) return false;
    final result = await _updateSettingsUseCase(
      settings.data.copyWith(readerFontSize: fontSize),
    );
    return !isClosed && result is Success<void>;
  }

  @override
  Future<void> close() async {
    // The fetch belongs to the reader route: closing it stops the request
    // instead of letting a large download run on in the background.
    cancelToken?.cancel();
    cancelToken = null;
    return super.close();
  }

  Future<BookEntity?> _resolveBook(String id) async {
    final snapshot = _findBookUseCase.snapshot(id);
    if (snapshot != null) return snapshot;
    final result = await _findBookUseCase(id);
    if (isClosed) return null;
    if (result is Success<BookEntity>) return result.data;
    if (result is FailureResult<BookEntity>) {
      emitSettled(MaktabaReaderError(result.failure.message));
    }
    return null;
  }

  Future<void> _loadSettings() async {
    final result = await _getSettingsUseCase();
    if (isClosed || result is! Success<MaktabaSettingsEntity>) return;
    fontSize = result.data.readerFontSize;
  }
}

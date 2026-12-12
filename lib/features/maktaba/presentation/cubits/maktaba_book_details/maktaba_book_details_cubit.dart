import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_contents_tree.dart';

/// Feeds the details sheet: the book, its contents tree and the chapter the
/// reader is inside. The sheet is not a route, so it owns this cubit.
class MaktabaBookDetailsCubit extends Cubit<MaktabaBookDetailsState> {
  MaktabaBookDetailsCubit(
    this._findBookUseCase,
    this._getBookContentUseCase,
    this._getHadithSectionsUseCase,
    this._getReadingPositionUseCase,
  ) : super(const MaktabaBookDetailsLoading());

  final FindMaktabaBookUseCase _findBookUseCase;
  final GetMaktabaBookContentUseCase _getBookContentUseCase;
  final GetMaktabaHadithSectionsUseCase _getHadithSectionsUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;

  String? _bookId;

  // Loads the book and its contents
  Future<void> load(String id) async {
    if (isClosed) return;
    _bookId = id;
    final resolved = await _resolveBook(id);
    if (isClosed || resolved == null) return;

    final position = _getReadingPositionUseCase.snapshot(
      resolved.readingPositionKey,
    );
    final activeKey = _activeKeyOf(position);
    final result = await _chaptersOf(resolved);
    if (isClosed) return;
    switch (result) {
      case Success(data: final chapters):
        emit(
          MaktabaBookDetailsLoaded(
            book: resolved,
            activeKey: activeKey,
            groups: maktabaContentsTree(
              chapters,
              bookTitle: resolved.title,
              activeKey: activeKey,
            ),
          ),
        );
      case FailureResult(:final failure):
        emit(MaktabaBookDetailsError(failure.message));
    }
  }

  // Retries the last load
  Future<void> retry() async {
    final id = _bookId;
    if (id != null) await load(id);
  }

  // Key of the chapter the reader stopped in: a hadith section number or an
  // OpenITI chapter name.
  String? _activeKeyOf(MaktabaReadingPositionEntity? position) {
    if (position == null) return null;
    final number = position.sectionNumber;
    if (number != null) return 'n$number';
    return position.section;
  }

  Future<BookEntity?> _resolveBook(String id) async {
    final snapshot = _findBookUseCase.snapshot(id);
    if (snapshot != null) return snapshot;
    final result = await _findBookUseCase(id);
    if (result is Success<BookEntity>) return result.data;
    if (result is FailureResult<BookEntity>) {
      emit(MaktabaBookDetailsError(result.failure.message));
    }
    return null;
  }

  Future<Result<List<MaktabaReaderChapter>>> _chaptersOf(
    BookEntity book,
  ) async {
    switch (book.kind) {
      case BookKind.openiti:
        final result = await _getBookContentUseCase(book);
        if (isClosed) return _cancelled();
        return switch (result) {
          Success(data: final content) => Result.success(<MaktabaReaderChapter>[
            for (final section in content.sections)
              if (section.name.isNotEmpty)
                MaktabaReaderChapter(
                  title: section.name,
                  name: section.name,
                  count: section.count,
                ),
          ]),
          FailureResult(:final failure) => Result.failure(failure),
        };
      case BookKind.hadith:
        final result = await _getHadithSectionsUseCase(book);
        if (isClosed) return _cancelled();
        return switch (result) {
          Success(data: final sections) => Result.success(
            <MaktabaReaderChapter>[
              for (final section in sections)
                MaktabaReaderChapter(
                  title: section.title.isEmpty
                      ? '${section.number}'
                      : section.title,
                  number: section.number,
                ),
            ],
          ),
          FailureResult(:final failure) => Result.failure(failure),
        };
    }
  }

  Result<List<MaktabaReaderChapter>> _cancelled() => const Result.failure(
    GeneralFailure(message: AppStrings.emptyTitle),
  );
}

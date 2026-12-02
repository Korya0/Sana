import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

class MaktabaBookDetailsCubit extends Cubit<MaktabaBookDetailsState> {
  // Creates cubit
  MaktabaBookDetailsCubit(
    this._findBookUseCase,
    this._isDownloadedUseCase,
    this._downloadUseCase,
    this._deleteDownloadUseCase,
    this._getReadingPositionUseCase,
  ) : super(MaktabaBookDetailsInitial());

  final FindMaktabaBookUseCase _findBookUseCase;
  final IsMaktabaBookDownloadedUseCase _isDownloadedUseCase;
  final DownloadMaktabaBookUseCase _downloadUseCase;
  final DeleteMaktabaBookDownloadUseCase _deleteDownloadUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;

  BookEntity? _book;
  String? _bookId;

  // Loads the book and its download state
  Future<void> load(String id) async {
    _bookId = id;
    emit(MaktabaBookDetailsLoading());
    final result = await _findBookUseCase(id);
    if (isClosed) return;
    switch (result) {
      case Success(data: final book):
        _book = book;
        final saved = await _isDownloadedUseCase(book);
        final position = await _getReadingPositionUseCase(
          book.readingPositionKey,
        );
        if (isClosed) return;
        final hasReadingPosition = switch (position) {
          Success(data: final value) => value != null,
          FailureResult() => false,
        };
        switch (saved) {
          case Success(data: final isDownloaded):
            emit(
              MaktabaBookDetailsLoaded(
                book: book,
                isDownloaded: isDownloaded,
                hasReadingPosition: hasReadingPosition,
              ),
            );
          case FailureResult():
            emit(
              MaktabaBookDetailsLoaded(
                book: book,
                isDownloaded: false,
                hasReadingPosition: hasReadingPosition,
              ),
            );
        }
      case FailureResult(:final failure):
        emit(MaktabaBookDetailsError(failure.message));
    }
  }

  // Retries the last load after an error
  Future<void> retry() async {
    final id = _bookId;
    if (id != null) await load(id);
  }

  // Rechecks the reading position after the reader may have saved one
  Future<void> refreshPosition() async {
    final current = state;
    final book = _book;
    if (book == null ||
        current is! MaktabaBookDetailsLoaded ||
        current.isBusy) {
      return;
    }
    final position = await _getReadingPositionUseCase(book.readingPositionKey);
    if (isClosed) return;
    final hasReadingPosition = switch (position) {
      Success(data: final value) => value != null,
      FailureResult() => false,
    };
    if (hasReadingPosition == current.hasReadingPosition) return;
    emit(
      MaktabaBookDetailsLoaded(
        book: current.book,
        isDownloaded: current.isDownloaded,
        hasReadingPosition: hasReadingPosition,
        isBusy: current.isBusy,
        actionError: current.actionError,
      ),
    );
  }

  // Downloads and saves the book; a failure keeps the page usable
  Future<void> download() async {
    final book = _book;
    final current = state;
    if (book == null ||
        current is! MaktabaBookDetailsLoaded ||
        current.isBusy) {
      return;
    }
    emit(
      MaktabaBookDetailsLoaded(
        book: book,
        isDownloaded: current.isDownloaded,
        hasReadingPosition: current.hasReadingPosition,
        isBusy: true,
      ),
    );
    final result = await _downloadUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          MaktabaBookDetailsLoaded(
            book: book,
            isDownloaded: true,
            hasReadingPosition: current.hasReadingPosition,
          ),
        );
      case FailureResult(:final failure):
        emit(
          MaktabaBookDetailsLoaded(
            book: book,
            isDownloaded: false,
            hasReadingPosition: current.hasReadingPosition,
            actionError: failure.message,
          ),
        );
    }
  }

  // Removes the saved text, keeping the reading position
  Future<void> deleteDownload() async {
    final book = _book;
    final current = state;
    if (book == null ||
        current is! MaktabaBookDetailsLoaded ||
        current.isBusy ||
        !current.isDownloaded) {
      return;
    }
    emit(
      MaktabaBookDetailsLoaded(
        book: book,
        isDownloaded: true,
        hasReadingPosition: current.hasReadingPosition,
        isBusy: true,
      ),
    );
    final result = await _deleteDownloadUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          MaktabaBookDetailsLoaded(
            book: book,
            isDownloaded: false,
            hasReadingPosition: current.hasReadingPosition,
          ),
        );
      case FailureResult(:final failure):
        emit(
          MaktabaBookDetailsLoaded(
            book: book,
            isDownloaded: true,
            hasReadingPosition: current.hasReadingPosition,
            actionError: failure.message,
          ),
        );
    }
  }
}

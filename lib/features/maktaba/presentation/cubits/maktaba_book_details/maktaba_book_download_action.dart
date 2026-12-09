import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

mixin MaktabaBookDownloadActionMixin on Cubit<MaktabaBookDetailsState> {
  BookEntity? get book;
  DownloadMaktabaBookUseCase get downloadUseCase;

  // Implemented by the cubit.
  void emitLoaded(
    BookEntity book, {
    required bool isDownloaded,
    required bool hasReadingPosition,
    bool isBusy = false,
    String? actionError,
  });
  void emitSettled(MaktabaBookDetailsState next);

  // Downloads and saves the book; a failure keeps the page usable
  Future<void> download() async {
    final currentBook = book;
    final current = state;
    if (currentBook == null ||
        current is! MaktabaBookDetailsLoaded ||
        current.isBusy) {
      return;
    }
    emitSettled(
      MaktabaBookDetailsLoaded(
        book: currentBook,
        isDownloaded: current.isDownloaded,
        hasReadingPosition: current.hasReadingPosition,
        isBusy: true,
      ),
    );
    final result = await downloadUseCase(currentBook);
    if (isClosed) return;
    switch (result) {
      case Success():
        emitLoaded(
          currentBook,
          isDownloaded: true,
          hasReadingPosition: current.hasReadingPosition,
        );
      case FailureResult(:final failure):
        emitSettled(
          MaktabaBookDetailsLoaded(
            book: currentBook,
            isDownloaded: false,
            hasReadingPosition: current.hasReadingPosition,
            actionError: failure.message,
          ),
        );
    }
  }
}

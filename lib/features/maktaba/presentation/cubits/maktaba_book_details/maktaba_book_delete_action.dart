import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

mixin MaktabaBookDeleteActionMixin on Cubit<MaktabaBookDetailsState> {
  BookEntity? get book;
  DeleteMaktabaBookDownloadUseCase get deleteDownloadUseCase;

  // Implemented by the cubit.
  void emitLoaded(
    BookEntity book, {
    required bool isDownloaded,
    required bool hasReadingPosition,
    bool isBusy = false,
    String? actionError,
  });
  void emitSettled(MaktabaBookDetailsState next);

  // Removes the saved text, keeping the reading position
  Future<void> deleteDownload() async {
    final currentBook = book;
    final current = state;
    if (currentBook == null ||
        current is! MaktabaBookDetailsLoaded ||
        current.isBusy ||
        !current.isDownloaded) {
      return;
    }
    emitSettled(
      MaktabaBookDetailsLoaded(
        book: currentBook,
        isDownloaded: true,
        hasReadingPosition: current.hasReadingPosition,
        isBusy: true,
      ),
    );
    final result = await deleteDownloadUseCase(currentBook);
    if (isClosed) return;
    switch (result) {
      case Success():
        emitSettled(
          MaktabaBookDetailsLoaded(
            book: currentBook,
            isDownloaded: false,
            hasReadingPosition: current.hasReadingPosition,
          ),
        );
      case FailureResult(:final failure):
        emitSettled(
          MaktabaBookDetailsLoaded(
            book: currentBook,
            isDownloaded: true,
            hasReadingPosition: current.hasReadingPosition,
            actionError: failure.message,
          ),
        );
    }
  }
}

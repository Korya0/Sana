import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

mixin MaktabaBookDetailsLoadMixin
    on
        Cubit<MaktabaBookDetailsState>,
        DelayedLoadingMixin<MaktabaBookDetailsState> {
  BookEntity? get book;
  set book(BookEntity? value);
  String? get bookId;
  set bookId(String? value);
  FindMaktabaBookUseCase get findBookUseCase;
  IsMaktabaBookDownloadedUseCase get isDownloadedUseCase;
  GetMaktabaReadingPositionUseCase get getReadingPositionUseCase;

  // Implemented by the cubit.
  void emitLoaded(
    BookEntity book, {
    required bool isDownloaded,
    required bool hasReadingPosition,
    bool isBusy = false,
    String? actionError,
  });
  void emitSettled(MaktabaBookDetailsState next);

  // Loads the book and its download state. A book already in the local index
  // is shown synchronously, so its first frame is complete, not blank.
  Future<void> load(String id) async {
    bookId = id;
    final snapshot = findBookUseCase.snapshot(id);
    if (snapshot != null) {
      book = snapshot;
      emitLoaded(
        snapshot,
        isDownloaded: isDownloadedUseCase.snapshot(snapshot),
        hasReadingPosition:
            getReadingPositionUseCase.snapshot(snapshot.readingPositionKey) !=
            null,
      );
      return;
    }

    if (state is! MaktabaBookDetailsLoaded) {
      scheduleLoading(MaktabaBookDetailsLoading());
    }
    final result = await findBookUseCase(id);
    if (isClosed) return;
    switch (result) {
      case Success(data: final found):
        book = found;
        final saved = await isDownloadedUseCase(found);
        final position = await getReadingPositionUseCase(
          found.readingPositionKey,
        );
        if (isClosed) return;
        final hasReadingPosition = switch (position) {
          Success(data: final value) => value != null,
          FailureResult() => false,
        };
        switch (saved) {
          case Success(data: final isDownloaded):
            emitLoaded(
              found,
              isDownloaded: isDownloaded,
              hasReadingPosition: hasReadingPosition,
            );
          case FailureResult():
            emitLoaded(
              found,
              isDownloaded: false,
              hasReadingPosition: hasReadingPosition,
            );
        }
      case FailureResult(:final failure):
        emitSettled(MaktabaBookDetailsError(failure.message));
    }
  }

  // Retries the last load after an error
  Future<void> retry() async {
    final id = bookId;
    if (id != null) await load(id);
  }
}

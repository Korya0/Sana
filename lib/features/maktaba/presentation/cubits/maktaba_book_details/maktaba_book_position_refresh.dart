import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

mixin MaktabaBookPositionRefreshMixin on Cubit<MaktabaBookDetailsState> {
  BookEntity? get book;
  GetMaktabaReadingPositionUseCase get getReadingPositionUseCase;

  // Implemented by the cubit.
  void emitSettled(MaktabaBookDetailsState next);

  // Rechecks the reading position after the reader may have saved one
  Future<void> refreshPosition() async {
    final current = state;
    final currentBook = book;
    if (currentBook == null ||
        current is! MaktabaBookDetailsLoaded ||
        current.isBusy) {
      return;
    }
    final position = await getReadingPositionUseCase(
      currentBook.readingPositionKey,
    );
    if (isClosed) return;
    final hasReadingPosition = switch (position) {
      Success(data: final value) => value != null,
      FailureResult() => false,
    };
    if (hasReadingPosition == current.hasReadingPosition) return;
    emitSettled(
      MaktabaBookDetailsLoaded(
        book: current.book,
        isDownloaded: current.isDownloaded,
        hasReadingPosition: hasReadingPosition,
        isBusy: current.isBusy,
        actionError: current.actionError,
      ),
    );
  }
}

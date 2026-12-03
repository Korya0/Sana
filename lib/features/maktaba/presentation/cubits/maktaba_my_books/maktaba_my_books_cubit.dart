import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_downloaded_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_state.dart';

class MaktabaMyBooksCubit extends Cubit<MaktabaMyBooksState> {
  // Creates cubit. When the books are already resolved this session, the list
  // is in place on the first frame; otherwise [load] fills it in.
  MaktabaMyBooksCubit(this._getDownloadedBooksUseCase)
    : super(_initialState(_getDownloadedBooksUseCase));

  final GetMaktabaDownloadedBooksUseCase _getDownloadedBooksUseCase;

  static MaktabaMyBooksState _initialState(
    GetMaktabaDownloadedBooksUseCase useCase,
  ) {
    final books = useCase.snapshot();
    return books == null
        ? const MaktabaMyBooksInitial()
        : MaktabaMyBooksLoaded(books);
  }

  // Loads every book saved on the device. A refresh keeps the current list on
  // screen until the new one arrives, so returning from a book never flashes a
  // loading view.
  Future<void> load() async {
    if (isClosed) return;
    final result = await _getDownloadedBooksUseCase();
    if (isClosed) return;
    switch (result) {
      case Success(data: final books):
        emit(MaktabaMyBooksLoaded(books));
      case FailureResult(:final failure):
        if (state is! MaktabaMyBooksLoaded) {
          emit(MaktabaMyBooksError(failure.message));
        }
    }
  }
}

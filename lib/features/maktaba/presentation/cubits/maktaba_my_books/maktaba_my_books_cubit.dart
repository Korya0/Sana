import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_downloaded_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_state.dart';

class MaktabaMyBooksCubit extends Cubit<MaktabaMyBooksState> {
  // Creates cubit
  MaktabaMyBooksCubit(this._getDownloadedBooksUseCase)
    : super(MaktabaMyBooksInitial());

  final GetMaktabaDownloadedBooksUseCase _getDownloadedBooksUseCase;

  // Loads every book saved on the device
  Future<void> load() async {
    if (isClosed) return;
    emit(MaktabaMyBooksLoading());
    final result = await _getDownloadedBooksUseCase();
    if (isClosed) return;
    switch (result) {
      case Success(data: final books):
        emit(MaktabaMyBooksLoaded(books));
      case FailureResult(:final failure):
        emit(MaktabaMyBooksError(failure.message));
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_state.dart';

class MaktabaHomeCubit extends Cubit<MaktabaHomeState> {
  // Creates cubit
  MaktabaHomeCubit(this._getCategoriesUseCase, this._getRecentBooksUseCase)
    : super(MaktabaHomeInitial());

  final GetMaktabaCategoriesUseCase _getCategoriesUseCase;
  final GetMaktabaRecentBooksUseCase _getRecentBooksUseCase;

  // Loads the category counts and the recent row together; a recent-books
  // failure never blocks the home, it only hides the row.
  Future<void> load() async {
    if (isClosed) return;
    // A refresh after returning from a book keeps the current content on
    // screen instead of flashing the loading skeleton.
    if (state is! MaktabaHomeLoaded) emit(MaktabaHomeLoading());
    final result = await _getCategoriesUseCase();
    if (isClosed) return;
    switch (result) {
      case Success(data: final categories):
        var recentBooks = const <BookEntity>[];
        final recentResult = await _getRecentBooksUseCase();
        if (isClosed) return;
        switch (recentResult) {
          case Success(data: final books):
            recentBooks = books;
          case FailureResult():
            recentBooks = const <BookEntity>[];
        }
        emit(
          MaktabaHomeLoaded(
            categories: categories,
            totalBooks: categories.fold(
              0,
              (total, category) => total + category.count,
            ),
            recentBooks: recentBooks,
          ),
        );
      case FailureResult(:final failure):
        emit(MaktabaHomeError(failure.message));
    }
  }
}

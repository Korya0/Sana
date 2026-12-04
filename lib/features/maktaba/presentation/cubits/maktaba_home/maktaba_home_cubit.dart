import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_state.dart';

class MaktabaHomeCubit extends Cubit<MaktabaHomeState> {
  // Creates cubit
  MaktabaHomeCubit(
    this._getCategoriesUseCase,
    this._getRecentBooksUseCase,
    this._getSettingsUseCase,
    this._updateSettingsUseCase,
  ) : super(MaktabaHomeInitial());

  final GetMaktabaCategoriesUseCase _getCategoriesUseCase;
  final GetMaktabaRecentBooksUseCase _getRecentBooksUseCase;
  final GetMaktabaSettingsUseCase _getSettingsUseCase;
  final UpdateMaktabaSettingsUseCase _updateSettingsUseCase;

  // Loads the category counts, the recent row, and whether the total card was
  // removed. A recent-books or settings failure never blocks the home.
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
        final settingsResult = await _getSettingsUseCase();
        if (isClosed) return;
        final showTotalCard = switch (settingsResult) {
          Success(data: final settings) => !settings.hideHomeTotal,
          FailureResult() => true,
        };
        emit(
          MaktabaHomeLoaded(
            categories: categories,
            totalBooks: categories.fold(
              0,
              (total, category) => total + category.count,
            ),
            recentBooks: recentBooks,
            showTotalCard: showTotalCard,
          ),
        );
      case FailureResult(:final failure):
        emit(MaktabaHomeError(failure.message));
    }
  }

  // Removes the total-books card for good. The settings are re-read first so a
  // concurrent change (font size, mirror) is not overwritten by stale values.
  Future<bool> hideTotalCard() async {
    final current = state;
    if (current is! MaktabaHomeLoaded || !current.showTotalCard) return true;

    final settingsResult = await _getSettingsUseCase();
    if (isClosed) return false;
    if (settingsResult is! Success<MaktabaSettingsEntity>) return false;

    final next = settingsResult.data.copyWith(hideHomeTotal: true);
    final writeResult = await _updateSettingsUseCase(next);
    if (isClosed) return false;
    if (writeResult is! Success<void>) return false;

    final latest = state;
    if (latest is MaktabaHomeLoaded) {
      emit(
        MaktabaHomeLoaded(
          categories: latest.categories,
          totalBooks: latest.totalBooks,
          recentBooks: latest.recentBooks,
          showTotalCard: false,
        ),
      );
    }
    return true;
  }
}

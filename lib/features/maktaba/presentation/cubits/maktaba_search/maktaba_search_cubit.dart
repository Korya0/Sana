import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/use_cases/search_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_state.dart';

class MaktabaSearchCubit extends Cubit<MaktabaSearchState> {
  // Creates cubit
  MaktabaSearchCubit(this._searchBooksUseCase) : super(MaktabaSearchInitial());

  final SearchMaktabaBooksUseCase _searchBooksUseCase;

  var _requestId = 0;
  String _lastQuery = '';

  // Searches the index; stale responses are ignored
  Future<void> search(String query) async {
    final trimmed = query.trim();
    _lastQuery = trimmed;
    if (trimmed.isEmpty) {
      _requestId++;
      emit(MaktabaSearchInitial());
      return;
    }

    final requestId = ++_requestId;
    emit(MaktabaSearchLoading());
    final result = await _searchBooksUseCase(trimmed);
    if (isClosed || requestId != _requestId) return;

    switch (result) {
      case Success(data: final results):
        if (results.isEmpty) {
          emit(MaktabaSearchEmpty(trimmed));
        } else {
          emit(MaktabaSearchLoaded(results: results, query: trimmed));
        }
      case FailureResult(:final failure):
        emit(MaktabaSearchError(failure.message));
    }
  }

  // Clears the query and its results
  void clear() {
    _requestId++;
    emit(MaktabaSearchInitial());
  }

  // Retries the last query after a failure
  Future<void> retry() => search(_lastQuery);
}

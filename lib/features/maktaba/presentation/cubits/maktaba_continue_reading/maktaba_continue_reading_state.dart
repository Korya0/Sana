import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_entry.dart';

sealed class MaktabaContinueReadingState {
  const MaktabaContinueReadingState();
}

class MaktabaContinueReadingLoading extends MaktabaContinueReadingState {
  const MaktabaContinueReadingLoading();
}

class MaktabaContinueReadingLoaded extends MaktabaContinueReadingState {
  const MaktabaContinueReadingLoaded({
    required this.started,
    required this.suggestions,
  });

  /// Books the user started, newest first, with their progress.
  final List<MaktabaBookEntry> started;

  /// Books offered when nothing was started yet.
  final List<MaktabaBookEntry> suggestions;

  bool get isEmpty => started.isEmpty && suggestions.isEmpty;
}

class MaktabaContinueReadingError extends MaktabaContinueReadingState {
  const MaktabaContinueReadingError(this.message);

  final String message;
}

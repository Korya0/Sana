import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

sealed class MaktabaBookDetailsState {
  // Creates state
  const MaktabaBookDetailsState();
}

class MaktabaBookDetailsInitial extends MaktabaBookDetailsState {}

class MaktabaBookDetailsLoading extends MaktabaBookDetailsState {}

class MaktabaBookDetailsLoaded extends MaktabaBookDetailsState {
  // Creates state
  const MaktabaBookDetailsLoaded({
    required this.book,
    required this.isDownloaded,
    this.hasReadingPosition = false,
    this.isBusy = false,
    this.actionError,
  });

  final BookEntity book;

  // Whether the text is saved on the device
  final bool isDownloaded;

  // Whether the reader has a saved position to resume
  final bool hasReadingPosition;

  // A download or delete action is running
  final bool isBusy;

  // Last download/delete failure message, null when the last action succeeded
  final String? actionError;
}

class MaktabaBookDetailsError extends MaktabaBookDetailsState {
  // Creates state
  const MaktabaBookDetailsError(this.message);

  final String message;
}

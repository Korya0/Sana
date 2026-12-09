import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_action_buttons.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_cover.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_info.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_saved_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_title.dart';

// The page itself: cover, title, info, status and the actions
class MaktabaBookDetailsLoadedBody extends StatelessWidget {
  const MaktabaBookDetailsLoadedBody({
    required this.book,
    required this.isDownloaded,
    required this.hasReadingPosition,
    required this.isBusy,
    required this.actionError,
    required this.onRead,
    required this.onDownload,
    required this.onDelete,
    super.key,
  });

  final BookEntity book;
  final bool isDownloaded;
  final bool hasReadingPosition;
  final bool isBusy;
  final String? actionError;
  final VoidCallback onRead;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      MaktabaBookDetailsCover(book: book, onPressed: onRead),
      MaktabaBookDetailsTitle(book: book),
      MaktabaBookDetailsInfo(book: book),
      MaktabaBookDetailsSavedState(isDownloaded: isDownloaded),
      if (actionError != null)
        MaktabaBookDetailsErrorText(message: actionError!),
      MaktabaBookDetailsActionButtons(
        hasReadingPosition: hasReadingPosition,
        isBusy: isBusy,
        isDownloaded: isDownloaded,
        onRead: onRead,
        onDownload: onDownload,
        onDelete: onDelete,
      ),
    ],
  );
}

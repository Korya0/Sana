import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';

// Reads online when the text is not saved; the reader decides which source
// to use, so a saved book keeps working offline.
Future<void> readMaktabaBook(BuildContext context, BookEntity book) async {
  await MaktabaNavigation.openReader(context, book);
  if (!context.mounted) return;
  await context.read<MaktabaBookDetailsCubit>().refreshPosition();
}

// Asks before a large download — every tafsir is a whole-book download —
// then starts it
Future<void> downloadMaktabaBook(
  BuildContext context,
  BookEntity book,
) async {
  final isTafsir = book.kind == BookKind.tafsir;
  if (isTafsir || book.sizeKb > MaktabaConstants.largeBookKb) {
    final confirmed = await CustomConfirmationDialog.show(
      context: context,
      title: isTafsir
          ? AppStrings.maktabaTafsirDownloadTitle
          : AppStrings.maktabaLargeBookTitle,
      message: isTafsir
          ? AppStrings.maktabaTafsirDownloadMessage(book.title)
          : AppStrings.maktabaLargeBookMessage(
              book.title,
              maktabaSizeLabel(book.sizeKb),
            ),
      confirmText: AppStrings.maktabaDownload,
      cancelText: AppStrings.cancel,
    );
    if (confirmed != true || !context.mounted) return;
  }
  if (!context.mounted) return;
  await context.read<MaktabaBookDetailsCubit>().download();
}

// Removes the saved text after a confirmation; the reading position stays
Future<void> deleteMaktabaBookDownload(
  BuildContext context,
  BookEntity book,
) async {
  final confirmed = await CustomConfirmationDialog.show(
    context: context,
    title: AppStrings.maktabaDeleteDownloadTitle,
    message: AppStrings.maktabaDeleteDownloadMessage(book.title),
    confirmText: AppStrings.maktabaDeleteDownload,
    cancelText: AppStrings.cancel,
  );
  if (confirmed != true || !context.mounted) return;
  await context.read<MaktabaBookDetailsCubit>().deleteDownload();
}

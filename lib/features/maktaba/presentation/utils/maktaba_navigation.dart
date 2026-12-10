import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_cubit.dart';

abstract final class MaktabaNavigation {
  // Every cover opens the book details page first, whatever its kind. Merely
  // viewing the details does not record the book as read; that happens when
  // the user actually opens the text.
  static Future<void> openBook(BuildContext context, BookEntity book) async {
    await context.push(AppRoutes.maktabaBookDetailsPath(book.id));
  }

  // Opens a book and refreshes the downloaded list on return (opening a book
  // may add or remove a download).
  static Future<void> openMyBook(BuildContext context, BookEntity book) async {
    await openBook(context, book);
    if (!context.mounted) return;
    unawaited(context.read<MaktabaMyBooksCubit>().load());
  }

  // Starts reading from the details page. The reader cubits restore the saved
  // section and scroll offset, so a returning user resumes where they stopped.
  static Future<void> openReader(BuildContext context, BookEntity book) async {
    await _markOpened(book);

    if (book.kind == BookKind.tafsir) {
      final surah = await _lastTafsirSurah(book.reference);
      if (!context.mounted) return;
      // The list is pushed first so the reader sits on top of it: the back
      // button then returns to the surah list instead of leaving maktaba.
      unawaited(
        context.push(AppRoutes.maktabaTafsirSurahsPath(book.reference)),
      );
      if (surah != null && context.mounted) {
        await context.push(AppRoutes.maktabaTafsirPath(book.reference, surah));
      }
      return;
    }

    if (!context.mounted) return;
    await context.push(AppRoutes.maktabaReaderPath(book.id));
  }

  // Last read surah of a tafsir, or null when it was never opened
  static Future<int?> _lastTafsirSurah(String slug) async {
    final result = await sl<GetMaktabaReadingPositionUseCase>()(
      'tafsir:$slug',
    );
    return switch (result) {
      Success(data: final position) => position?.surah,
      FailureResult() => null,
    };
  }

  // Records the book for the home "continue reading" row before the reader
  // opens, so the row is ready when the user comes back. Best effort: a
  // storage failure never blocks opening the book.
  static Future<void> _markOpened(BookEntity book) async {
    await sl<MarkMaktabaBookOpenedUseCase>()(book.id);
  }
}

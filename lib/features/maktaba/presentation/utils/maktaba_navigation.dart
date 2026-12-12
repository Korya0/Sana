import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';

abstract final class MaktabaNavigation {
  // Opens the books screen
  static void openBooks(BuildContext context) =>
      context.pushNamed<void>(AppRoutes.maktabaView);

  // Leaves the reader: back to whatever opened it, otherwise to the books
  // screen, so the end of a book always has a way out.
  static void leaveReader(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }
    router.go(AppRoutes.maktabaView);
  }

  // Opens the reader at the saved position of a book. The chapter and offset
  // come from a contents row or a bookmark, and win over the saved position.
  static Future<void> openReader(
    BuildContext context,
    BookEntity book, {
    String? section,
    int? sectionNumber,
    double? offset,
  }) async {
    // The book is recorded before the reader opens, so the home card already
    // shows it when the user comes back.
    await sl<MarkMaktabaBookOpenedUseCase>()(book.id);
    if (!context.mounted) return;
    final query = <String, String>{};
    if (section != null) query[AppRoutes.maktabaSectionParam] = section;
    if (sectionNumber != null) {
      query[AppRoutes.maktabaSectionNumberParam] = '$sectionNumber';
    }
    if (offset != null) query[AppRoutes.maktabaOffsetParam] = '$offset';
    await context.pushNamed<void>(
      AppRoutes.maktabaReaderView,
      pathParameters: <String, String>{AppRoutes.maktabaBookIdParam: book.id},
      queryParameters: query,
    );
  }

  // Opens the reader on the page a bookmark points at
  static Future<void> openBookmark(
    BuildContext context,
    MaktabaBookmarkEntity bookmark,
  ) async {
    final result = await sl<FindMaktabaBookUseCase>()(bookmark.bookId);
    if (result is! Success<BookEntity> || !context.mounted) return;
    await openReader(
      context,
      result.data,
      section: bookmark.section,
      sectionNumber: bookmark.sectionNumber,
      offset: bookmark.offset,
    );
  }
}

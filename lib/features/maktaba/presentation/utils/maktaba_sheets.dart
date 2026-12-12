import 'package:flutter/material.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_bookmarks_sheet.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_details_sheet.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_font_size_sheet.dart';

/// The three sheets of the feature. None of them is a route: they are opened
/// from the card, the books screen and the reader toolbar.
abstract final class MaktabaSheets {
  // Book details, returning the chapter the user picked from the contents
  static Future<MaktabaReaderChapter?> showDetails(
    BuildContext context,
    String bookId,
  ) => AppBottomSheet.show<MaktabaReaderChapter>(
    context: context,
    child: MaktabaDetailsSheet(bookId: bookId),
  );

  // «فواصل», returning the bookmark the user picked
  static Future<MaktabaBookmarkEntity?> showBookmarks(BuildContext context) =>
      AppBottomSheet.show<MaktabaBookmarkEntity>(
        context: context,
        child: const MaktabaBookmarksSheet(),
      );

  // Font size with a live preview
  static Future<void> showFontSize(
    BuildContext context, {
    required double fontSize,
    required ValueChanged<double> onChanged,
  }) => AppBottomSheet.show<void>(
    context: context,
    child: MaktabaFontSizeSheet(
      fontSize: fontSize,
      onChanged: onChanged,
    ),
  );
}

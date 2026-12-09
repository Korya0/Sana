import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_books_filter_header.dart';

class MaktabaBooksLoadedBody extends StatelessWidget {
  const MaktabaBooksLoadedBody({
    required this.books,
    required this.totalBooks,
    required this.query,
    required this.onQueryChanged,
    required this.onBookPressed,
    super.key,
  });

  final List<BookEntity> books;
  final int totalBooks;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final void Function(BookEntity book) onBookPressed;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      MaktabaBooksFilterHeader(
        totalBooks: totalBooks,
        resultsCount: books.length,
        query: query,
        onQueryChanged: onQueryChanged,
      ),

      // Books
      if (books.isEmpty)
        const SliverToBoxAdapter(
          child: AppStateView(
            icon: AppIcons.empty,
            title: AppStrings.maktabaNoBooks,
            isEmbedded: true,
          ),
        )
      else
        AppSliverGrid.count(
          crossAxisCount: 3,
          childAspectRatio: AppConstants.maktabaCoverAspectRatio,
          mainAxisSpacing: AppSize.p8,
          crossAxisSpacing: AppSize.p8,
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            return MaktabaCoverCard(
              book: book,
              onPressed: () => onBookPressed(book),
            );
          },
        ),
      SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
    ],
  );
}

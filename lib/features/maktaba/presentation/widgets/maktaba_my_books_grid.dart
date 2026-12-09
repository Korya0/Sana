import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

class MaktabaMyBooksGrid extends StatelessWidget {
  const MaktabaMyBooksGrid({
    required this.books,
    required this.onBookPressed,
    super.key,
  });

  final List<BookEntity> books;
  final void Function(BookEntity book) onBookPressed;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      // Count
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            AppStrings.maktabaBooksCount(books.length),
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ),

      // Covers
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

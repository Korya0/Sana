import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_hero_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_home_categories.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_home_recent_section.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_my_books_entry_card.dart';

class MaktabaHomeLoadedBody extends StatelessWidget {
  const MaktabaHomeLoadedBody({
    required this.categories,
    required this.totalBooks,
    required this.recentBooks,
    required this.showTotalCard,
    required this.onHideTotal,
    super.key,
  });

  final List<MaktabaCategoryEntity> categories;
  final int totalBooks;
  final List<BookEntity> recentBooks;
  final bool showTotalCard;
  final VoidCallback onHideTotal;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      if (showTotalCard)
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          sliver: SliverToBoxAdapter(
            child: MaktabaHeroCard(
              totalBooks: totalBooks,
              onHide: onHideTotal,
            ),
          ),
        ),

      // My books — every downloaded text
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: const SliverToBoxAdapter(child: MaktabaMyBooksEntryCard()),
      ),

      if (recentBooks.isNotEmpty) MaktabaHomeRecentSection(books: recentBooks),

      MaktabaHomeCategories(categories: categories),
      SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
    ],
  );
}

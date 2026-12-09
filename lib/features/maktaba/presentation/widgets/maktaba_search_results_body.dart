import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

class MaktabaSearchResultsBody extends StatelessWidget {
  const MaktabaSearchResultsBody({
    required this.results,
    required this.onBookPressed,
    super.key,
  });

  final List<BookEntity> results;
  final void Function(BookEntity book) onBookPressed;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      // Result count
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            AppStrings.maktabaSearchResults(results.length),
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ),

      // Results — the same cover cards as a category list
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
        itemCount: results.length,
        itemBuilder: (context, index) {
          final book = results[index];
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

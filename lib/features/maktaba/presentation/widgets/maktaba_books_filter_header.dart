import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';

class MaktabaBooksFilterHeader extends StatelessWidget {
  const MaktabaBooksFilterHeader({
    required this.totalBooks,
    required this.resultsCount,
    required this.query,
    required this.onQueryChanged,
    super.key,
  });

  final int totalBooks;
  final int resultsCount;
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      // Live filter
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p8,
        ),
        sliver: SliverToBoxAdapter(
          child: AppTextField(
            hint: AppStrings.maktabaSearchHint,
            leading: Icon(
              AppIcons.search,
              size: AppSize.icon20,
              color: context.color.iconSecondary,
            ),
            onChanged: onQueryChanged,
          ),
        ),
      ),

      // Count
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.maktabaBooksCount(totalBooks),
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ),
              if (query.trim().isNotEmpty)
                Text(
                  AppStrings.maktabaSearchResults(resultsCount),
                  style: AppTextStyles.font12W500Secondary(context),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

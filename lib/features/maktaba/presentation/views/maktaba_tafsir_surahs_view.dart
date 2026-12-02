import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';

class MaktabaTafsirSurahsView extends StatelessWidget {
  const MaktabaTafsirSurahsView({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Header
        CommonSliverAppBar(
          title: maktabaTafsirTitle(slug),
          showBack: true,
          onBackPressed: () => context.pop(),
        ),

        // Intro
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              AppStrings.maktabaChooseSurah,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ),
        ),

        // Surahs
        AppSliverList(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          itemCount: maktabaSurahNames.length,
          separatorBuilder: (_, _) => AppGap.h(AppSize.p8),
          itemBuilder: (context, index) {
            final number = index + 1;
            final ayahCount = index < maktabaSurahAyahCounts.length
                ? maktabaSurahAyahCounts[index]
                : 0;
            return _SurahTile(
              number: number,
              name: maktabaSurahNames[index],
              ayahCount: ayahCount,
              onPressed: () =>
                  context.push(AppRoutes.maktabaTafsirPath(slug, number)),
            );
          },
        ),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({
    required this.number,
    required this.name,
    required this.ayahCount,
    required this.onPressed,
  });

  final int number;
  final String name;
  final int ayahCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onPressed,
    semanticLabel: AppStrings.maktabaSurahTitle(name),
    excludeChildSemantics: true,
    child: AppSectionCard(
      padding: EdgeInsets.all(AppSize.p12),
      child: Row(
        children: [
          // Surah number
          Container(
            width: AppSize.w40,
            height: AppSize.w40,
            decoration: BoxDecoration(
              color: context.color.surfaceBrand,
              borderRadius: BorderRadius.circular(AppSize.r12),
            ),
            child: Center(
              child: Text(
                '$number',
                maxLines: AppConstants.maxOneLine,
                style: AppTextStyles.font14W700Brand(context),
              ),
            ),
          ),
          AppGap.w(AppSize.p12),

          // Name and ayah count
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.maktabaSurahTitle(name),
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                if (ayahCount > 0) ...[
                  AppGap.h(AppSize.p2),
                  Text(
                    AppStrings.maktabaSurahAyahs(ayahCount),
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12W500Secondary(context),
                  ),
                ],
              ],
            ),
          ),
          AppGap.w(AppSize.p8),

          // Open indicator
          Icon(
            AppIcons.arrowForward,
            size: AppSize.icon20,
            color: context.color.iconSecondary,
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_surah_tile.dart';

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
            return MaktabaSurahTile(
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

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/home_category_card.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Reading section
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: AppSize.shp.copyWith(top: AppSize.stp),
            sliver: SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSize.contentMaxWidth,
                ),
                child: const QuranReadingSection(),
              ),
            ),
          ),
        ),

        // Islamic tools section
        SliverPadding(
          padding: AppSize.shp.copyWith(top: AppSize.p24),
          sliver: SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSize.contentMaxWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppSectionHeader(
                    title: AppStrings.islamicToolsSection,
                  ),
                  AppGap.h(AppSize.p8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: HomeCategoryCard(
                          icon: AppIcons.zakat,
                          title: AppStrings.zakatTitle,
                          subtitle: AppStrings.zakatHomeSubtitle,
                          onTap: () => context.push(AppRoutes.zakatView),
                        ),
                      ),
                      AppGap.w(AppSize.p12),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}

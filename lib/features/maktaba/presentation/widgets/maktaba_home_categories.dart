import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_category_tile.dart';

class MaktabaHomeCategories extends StatelessWidget {
  const MaktabaHomeCategories({required this.categories, super.key});

  final List<MaktabaCategoryEntity> categories;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p16,
        ),
        sliver: const SliverToBoxAdapter(
          child: AppSectionHeader(title: AppStrings.maktabaSections),
        ),
      ),
      AppSliverList(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        itemCount: categories.length,
        separatorBuilder: (_, _) => AppGap.h(AppSize.p8),
        itemBuilder: (context, index) {
          final category = categories[index];
          return MaktabaCategoryTile(
            category: category,
            onPressed: () =>
                context.push(AppRoutes.maktabaBooksPath(category.category)),
          );
        },
      ),
    ],
  );
}

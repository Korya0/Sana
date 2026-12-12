import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/animations/app_fade_through_switcher.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_card.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/layout/app_content_width.dart';
import 'package:sana/core/widgets/states/app_state_strip.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_state.dart';
import 'package:sana/features/azkar/presentation/utils/open_custom_azkar_form.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_grid.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_skeleton.dart';

class AzkarSection extends StatelessWidget {
  const AzkarSection({super.key, this.onOptionsPressed});

  final VoidCallback? onOptionsPressed;

  Future<void> _create(BuildContext context) => OpenCustomAzkarForm.andReload(
    context,
    reload: () => context.read<AzkarCategoriesCubit>().loadCategories(),
  );

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: AppSize.shp.copyWith(top: AppSize.p12),
        sliver: SliverToBoxAdapter(
          child: AppSectionHeader(
            title: AppStrings.azkarTitle,
            trailing: onOptionsPressed == null
                ? null
                : AppIconButton(
                    icon: AppIcons.more,
                    tooltip: AppStrings.azkarOptions,
                    onPressed: onOptionsPressed,
                  ),
          ),
        ),
      ),
      BlocBuilder<AzkarCategoriesCubit, AzkarCategoriesState>(
        builder: (context, state) {
          final fillsViewport =
              state is AzkarCategoriesLoaded ||
              state is AzkarCategoriesPartial ||
              state is AzkarCategoriesInitial ||
              state is AzkarCategoriesLoading;
          final content = AppFadeThroughSwitcher(
            child: switch (state) {
              AzkarCategoriesLoaded(:final categories) => KeyedSubtree(
                key: const ValueKey('grid'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.topCenter,
                        child: AzkarCategoriesGrid(
                          categories: categories,
                          scrollable: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AzkarCategoriesPartial(:final categories, :final failure) =>
                KeyedSubtree(
                  key: const ValueKey('partial'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppStateStrip(
                        message: failure.message,
                        onRetry: () => unawaited(
                          context.read<AzkarCategoriesCubit>().loadCategories(),
                        ),
                      ),
                      AppGap.h(AppSize.p8),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.topCenter,
                          child: AzkarCategoriesGrid(
                            categories: categories,
                            scrollable: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              AzkarCategoriesEmpty() => KeyedSubtree(
                key: const ValueKey('empty'),
                child: Center(
                  child: AppContentWidth(
                    child: AppSectionCard(
                      // The inline variant carries its own 16 padding.
                      padding: EdgeInsets.zero,
                      child: AppStateView(
                        icon: AppIcons.azkar,
                        title: AppStrings.azkarCategoriesEmptyTitle,
                        message: AppStrings.azkarCategoriesEmptyMessage,
                        buttonLabel: AppStrings.addCustomAzkar,
                        onPressed: () => unawaited(_create(context)),
                        variant: AppStateVariant.inline,
                      ),
                    ),
                  ),
                ),
              ),
              AzkarCategoriesError(:final failure) => KeyedSubtree(
                key: const ValueKey('error'),
                child: Center(
                  child: AppContentWidth(
                    child: AppSectionCard(
                      padding: EdgeInsets.zero,
                      child: AppStateView(
                        icon: AppIcons.error,
                        title: AppStrings.azkarLoadError,
                        message: failure.message,
                        buttonLabel: AppStrings.tryAgain,
                        onPressed: () => unawaited(
                          context.read<AzkarCategoriesCubit>().loadCategories(),
                        ),
                        secondaryButtonLabel: AppStrings.addCustomAzkar,
                        onSecondaryPressed: () => unawaited(_create(context)),
                        variant: AppStateVariant.inline,
                      ),
                    ),
                  ),
                ),
              ),
              AzkarCategoriesInitial() ||
              AzkarCategoriesLoading() => const KeyedSubtree(
                key: ValueKey('skeleton'),
                child: AzkarCategoriesSkeleton(scrollable: true),
              ),
            },
          );

          // Bottom clearance (sbp + gesture inset) lives inside the padded
          // content so fill-viewport states fit without scrolling.
          final paddedContent = Padding(
            padding: AppSize.shp.copyWith(
              bottom: AppSize.sbp + context.bottomPadding,
            ),
            child: content,
          );

          return fillsViewport
              ? SliverFillRemaining(
                  hasScrollBody: true,
                  child: paddedContent,
                )
              : SliverToBoxAdapter(child: paddedContent);
        },
      ),
    ],
  );
}

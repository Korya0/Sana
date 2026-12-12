import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_state.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_list_skeleton.dart';

class ZikrListContent extends StatelessWidget {
  const ZikrListContent({
    required this.onRetry,
    required this.categoryKey,
    super.key,
  });

  final String categoryKey;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, sliverConstraints) {
      // Full-screen minHeight inside a SliverFillRemaining double-counts the
      // app bar; pass the real remaining extent to the state views instead.
      // Subtract the bottom clearance (p32 + gesture inset) so fitting
      // states never scroll under the gesture bar.
      final fillHeight =
          sliverConstraints.remainingPaintExtent -
          (AppSize.p32 + context.bottomPadding);
      return BlocBuilder<AzkarCubit, AzkarState>(
        buildWhen: (previous, current) {
          if (previous.runtimeType != current.runtimeType) return true;
          if (previous is AzkarLoaded && current is AzkarLoaded) {
            return previous.firstIncompleteIndex !=
                    current.firstIncompleteIndex ||
                previous.counters != current.counters ||
                previous.selectedIndex != current.selectedIndex ||
                !identical(previous.azkar, current.azkar) ||
                previous.azkar.length != current.azkar.length;
          }
          return false;
        },
        builder: (context, state) => switch (state) {
          AzkarLoading() || AzkarInitial() => const ZikrListSkeleton(),
          AzkarError(:final failure) => SliverFillRemaining(
            hasScrollBody: false,
            child: AppStateView.error(
              message: failure.message,
              onRetry: onRetry,
              fillHeight: fillHeight,
            ),
          ),
          AzkarEmpty() => SliverFillRemaining(
            hasScrollBody: false,
            child: AppStateView.empty(
              message: AppStrings.azkarEmpty,
              fillHeight: fillHeight,
            ),
          ),
          AzkarLoaded() => _loadedSliver(context, state, fillHeight),
        },
      );
    },
  );

  Widget _loadedSliver(
    BuildContext context,
    AzkarLoaded state,
    double fillHeight,
  ) {
    final cubit = context.read<AzkarCubit>();
    final index = state.currentIndex;
    final zikr = state.azkar[index];

    return SliverToBoxAdapter(
      child: SizedBox(
        height: fillHeight,
        child: Padding(
          padding: AppSize.shp.copyWith(top: AppSize.p8),
          child: Column(
            children: [
              _ZikrProgressHeader(
                total: state.azkar.length,
                listProgress: state.listProgress,
                completedCount: state.completedCount,
                canGoPrevious: index > 0,
                canGoNext:
                    index < state.azkar.length - 1 ||
                    (state.firstIncompleteIndex != null &&
                        state.firstIncompleteIndex != index),
                onPrevious: cubit.selectPreviousZikr,
                onNext: cubit.selectNextZikr,
              ),
              AppGap.h(AppSize.p12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: context.shouldReduceMotion
                      ? Duration.zero
                      : AppDurations.ms180,
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: ZikrItemCard(
                    key: ValueKey<int>(zikr.id),
                    zikr: zikr,
                    categoryTitle: state.resolvedTitle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZikrProgressHeader extends StatelessWidget {
  const _ZikrProgressHeader({
    required this.total,
    required this.listProgress,
    required this.completedCount,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  final int total;
  final double listProgress;
  final int completedCount;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _ProgressNavigationButton(
        icon: AppIcons.back,
        label: AppStrings.previous,
        onPressed: canGoPrevious ? onPrevious : null,
      ),
      AppGap.w(AppSize.p4),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Text(
                AppStrings.readAzkarCount(completedCount, total),
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
            AppGap.h(AppSize.p4),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: AppConstants.progressStart,
                end: listProgress,
              ),
              duration: context.shouldReduceMotion
                  ? Duration.zero
                  : AppDurations.ms400,
              curve: AppCurves.easeOutCubic,
              builder: (context, value, _) {
                final litDots = value * tasbeehDotCount;
                return Row(
                  children: [
                    for (var index = 0; index < tasbeehDotCount; index++)
                      Expanded(
                        child: Center(
                          child: SizedBox.square(
                            dimension: AppSize.p6,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color.lerp(
                                  context.color.trackColor,
                                  context.color.primary,
                                  (litDots - index)
                                      .clamp(
                                        AppConstants.progressStart,
                                        AppConstants.progressComplete,
                                      )
                                      .toDouble(),
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      AppGap.w(AppSize.p4),
      _ProgressNavigationButton(
        icon: AppIcons.arrowForward,
        label: AppStrings.next,
        onPressed: canGoNext ? onNext : null,
      ),
    ],
  );
}

class _ProgressNavigationButton extends StatelessWidget {
  const _ProgressNavigationButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onPressed,
    semanticLabel: label,
    disabledOpacity: AppConstants.opacityDisabled,
    child: SizedBox(
      width: AppSize.w48,
      height: AppSize.h48,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: AppSize.icon16,
            color: context.color.iconNeutral,
          ),
          AppGap.h(AppSize.p2),
          Text(
            label,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ],
      ),
    ),
  );
}

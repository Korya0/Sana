import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/layout/app_content_width.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_state.dart';
import 'package:sana/features/azkar/presentation/utils/open_custom_azkar_form.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_list/custom_azkar_list_section.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_list/custom_azkar_list_skeleton.dart';

class CustomAzkarListView extends StatelessWidget {
  const CustomAzkarListView({super.key});

  // Creation lives here so the home options sheet only needs the management entry.
  Future<void> _openCreate(BuildContext context) =>
      OpenCustomAzkarForm.andReload(
        context,
        reload: () async {
          await context.read<CustomAzkarCubit>().loadCustomCategories();
        },
      );

  @override
  Widget build(BuildContext context) => BlocProvider<CustomAzkarCubit>(
    create: (context) {
      final cubit = sl<CustomAzkarCubit>();
      unawaited(cubit.loadCustomCategories());
      return cubit;
    },
    child: Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          BlocSelector<CustomAzkarCubit, CustomAzkarState, bool>(
            selector: (state) =>
                state is CustomAzkarLoaded && state.categories.isNotEmpty,
            builder: (context, hasItems) => CommonSliverAppBar(
              title: AppStrings.customAzkar,
              isPinned: true,
              // Create action only when the list has items; the empty state
              // already offers the same action in the body.
              actions: hasItems
                  ? [
                      AppIconButton(
                        icon: AppIcons.addCircle,
                        tooltip: AppStrings.addCustomAzkar,
                        onPressed: () => unawaited(_openCreate(context)),
                      ),
                    ]
                  : null,
            ),
          ),
          // Body
          SliverLayoutBuilder(
            builder: (context, sliverConstraints) {
              // The error state must fit the space below the app bar instead
              // of forcing a full-screen height into the outer scroll extent.
              // Subtract the bottom clearance (sbp + gesture inset) so
              // fitting states never scroll under the gesture bar.
              final fillHeight =
                  sliverConstraints.remainingPaintExtent -
                  (AppSize.sbp + context.bottomPadding);
              return BlocBuilder<CustomAzkarCubit, CustomAzkarState>(
                builder: (context, state) => switch (state) {
                  CustomAzkarLoading() || CustomAzkarInitial() =>
                    const _DelayedCustomAzkarListSkeleton(),
                  CustomAzkarError(:final failure) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppStateView.error(
                      message: failure.message,
                      onRetry: () => unawaited(
                        context.read<CustomAzkarCubit>().loadCustomCategories(),
                      ),
                      fillHeight: fillHeight,
                    ),
                  ),
                  CustomAzkarEmpty() => SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppStateView(
                      icon: AppIcons.azkar,
                      title: AppStrings.noCustomAzkarYet,
                      buttonLabel: AppStrings.addCustomAzkar,
                      onPressed: () => unawaited(_openCreate(context)),
                      fillHeight: fillHeight,
                    ),
                  ),
                  CustomAzkarLoaded(:final categories) => SliverLayoutBuilder(
                    builder: (context, constraints) {
                      // Center and cap the list at the content width on
                      // tablets, keeping the sliver structure intact.
                      final extra =
                          (constraints.crossAxisExtent -
                              AppContentWidth.maxContentWidth) /
                          2;
                      final horizontal = extra > 0 ? extra : 0.0;
                      return SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: horizontal),
                        sliver: CustomAzkarListSection(
                          categories: categories,
                        ),
                      );
                    },
                  ),
                },
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _DelayedCustomAzkarListSkeleton extends StatefulWidget {
  const _DelayedCustomAzkarListSkeleton();

  @override
  State<_DelayedCustomAzkarListSkeleton> createState() =>
      _DelayedCustomAzkarListSkeletonState();
}

class _DelayedCustomAzkarListSkeletonState
    extends State<_DelayedCustomAzkarListSkeleton> {
  static const _delay = AppDurations.ms150;
  bool _showSkeleton = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_delay, () {
      if (mounted) {
        setState(() => _showSkeleton = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _showSkeleton
      ? const CustomAzkarListSkeleton()
      : const SliverToBoxAdapter(child: SizedBox.shrink());
}

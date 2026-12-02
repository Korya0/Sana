import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_loading_view.dart';

class MaktabaSearchView extends StatelessWidget {
  const MaktabaSearchView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaSearchCubit>(
    create: (_) => sl<MaktabaSearchCubit>(),
    child: const _MaktabaSearchContent(),
  );
}

class _MaktabaSearchContent extends StatefulWidget {
  const _MaktabaSearchContent();

  @override
  State<_MaktabaSearchContent> createState() => _MaktabaSearchContentState();
}

class _MaktabaSearchContentState extends State<_MaktabaSearchContent> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<MaktabaSearchCubit>().clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Header
        CommonSliverAppBar(
          title: AppStrings.maktabaSearch,
          showBack: true,
          onBackPressed: () => context.pop(),
        ),

        // Query
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          sliver: SliverToBoxAdapter(
            child: AppTextField(
              controller: _controller,
              autofocus: true,
              hint: AppStrings.maktabaSearchHint,
              leading: Icon(
                AppIcons.search,
                size: AppSize.icon20,
                color: context.color.iconSecondary,
              ),
              trailing: BlocBuilder<MaktabaSearchCubit, MaktabaSearchState>(
                builder: (context, state) => state is MaktabaSearchInitial
                    ? const SizedBox.shrink()
                    : AppIconButton(
                        icon: AppIcons.close,
                        tooltip: AppStrings.maktabaClear,
                        onPressed: _clear,
                      ),
              ),
              onChanged: context.read<MaktabaSearchCubit>().search,
            ),
          ),
        ),

        // Body
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            // The state views centre inside the space left by the app bar and
            // the search field.
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<MaktabaSearchCubit, MaktabaSearchState>(
              builder: (context, state) => switch (state) {
                MaktabaSearchLoaded(:final results) => SliverMainAxisGroup(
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
                          onPressed: () => unawaited(
                            MaktabaNavigation.openBook(context, book),
                          ),
                        );
                      },
                    ),
                    SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
                  ],
                ),
                MaktabaSearchEmpty() => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppStateView(
                    icon: AppIcons.empty,
                    title: AppStrings.maktabaNoResults,
                    message: AppStrings.maktabaSearchResults(0),
                    fillHeight: fillHeight,
                  ),
                ),
                MaktabaSearchError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () => unawaited(
                      context.read<MaktabaSearchCubit>().retry(),
                    ),
                    fillHeight: fillHeight,
                  ),
                ),
                MaktabaSearchLoading() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: MaktabaLoadingView(
                    message: AppStrings.maktabaSearching,
                  ),
                ),
                MaktabaSearchInitial() => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppStateView(
                    icon: AppIcons.search,
                    title: AppStrings.maktabaSearch,
                    message: AppStrings.maktabaSearchIntro,
                    fillHeight: fillHeight,
                  ),
                ),
              },
            );
          },
        ),
      ],
    ),
  );
}

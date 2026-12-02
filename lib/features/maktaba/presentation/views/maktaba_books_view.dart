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
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_sort.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_loading_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sort_sheet.dart';

class MaktabaBooksView extends StatelessWidget {
  const MaktabaBooksView({required this.categoryKey, super.key});

  final String categoryKey;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaBooksCubit>(
    create: (_) {
      final cubit = sl<MaktabaBooksCubit>();
      unawaited(cubit.load(categoryKey));
      return cubit;
    },
    child: _MaktabaBooksContent(categoryKey: categoryKey),
  );
}

class _MaktabaBooksContent extends StatelessWidget {
  const _MaktabaBooksContent({required this.categoryKey});

  final String categoryKey;

  Future<void> _openSort(BuildContext context) async {
    final cubit = context.read<MaktabaBooksCubit>();
    final state = cubit.state;
    if (state is! MaktabaBooksLoaded) return;

    final sort = await AppBottomSheet.show<MaktabaBookSort>(
      context: context,
      child: MaktabaSortSheet(selected: state.sort),
    );
    if (sort != null) cubit.setSort(sort);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Header
        CommonSliverAppBar(
          title: maktabaCategoryTitle(categoryKey),
          showBack: true,
          onBackPressed: () => context.pop(),
          actions: [
            BlocBuilder<MaktabaBooksCubit, MaktabaBooksState>(
              builder: (context, state) => AppIconButton(
                icon: AppIcons.maktabaSort,
                tooltip: AppStrings.maktabaSort,
                onPressed: state is MaktabaBooksLoaded
                    ? () => unawaited(_openSort(context))
                    : null,
              ),
            ),
          ],
        ),

        // Body
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            // The state views centre inside the space left by the app bar.
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<MaktabaBooksCubit, MaktabaBooksState>(
              builder: (context, state) => switch (state) {
                MaktabaBooksLoaded(
                  :final books,
                  :final totalBooks,
                  :final query,
                ) =>
                  SliverMainAxisGroup(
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
                            onChanged: context
                                .read<MaktabaBooksCubit>()
                                .setQuery,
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
                                  style: AppTextStyles.font12W500Secondary(
                                    context,
                                  ),
                                ),
                              ),
                              if (query.trim().isNotEmpty)
                                Text(
                                  AppStrings.maktabaSearchResults(books.length),
                                  style: AppTextStyles.font12W500Secondary(
                                    context,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Books
                      if (books.isEmpty)
                        const SliverToBoxAdapter(
                          child: AppStateView(
                            icon: AppIcons.empty,
                            title: AppStrings.maktabaNoBooks,
                            isEmbedded: true,
                          ),
                        )
                      else
                        AppSliverGrid.count(
                          crossAxisCount: 3,
                          childAspectRatio:
                              AppConstants.maktabaCoverAspectRatio,
                          mainAxisSpacing: AppSize.p8,
                          crossAxisSpacing: AppSize.p8,
                          padding: EdgeInsets.only(
                            left: AppSize.p16,
                            right: AppSize.p16,
                            top: AppSize.p12,
                          ),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index];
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
                MaktabaBooksError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () => unawaited(
                      context.read<MaktabaBooksCubit>().load(categoryKey),
                    ),
                    fillHeight: fillHeight,
                  ),
                ),
                MaktabaBooksInitial() ||
                MaktabaBooksLoading() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: MaktabaLoadingView(
                    message: AppStrings.maktabaLoadingBooks,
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

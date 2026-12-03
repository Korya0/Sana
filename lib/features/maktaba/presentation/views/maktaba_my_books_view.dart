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
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

/// «كتبي»: every book whose text is saved on the device, in one place.
class MaktabaMyBooksView extends StatelessWidget {
  const MaktabaMyBooksView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaMyBooksCubit>(
    create: (_) {
      final cubit = sl<MaktabaMyBooksCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _MaktabaMyBooksContent(),
  );
}

class _MaktabaMyBooksContent extends StatelessWidget {
  const _MaktabaMyBooksContent();

  // Opening a book may add or remove a download, so the list refreshes on return
  Future<void> _openBook(BuildContext context, BookEntity book) async {
    await MaktabaNavigation.openBook(context, book);
    if (!context.mounted) return;
    unawaited(context.read<MaktabaMyBooksCubit>().load());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Header
        CommonSliverAppBar(
          title: AppStrings.maktabaMyBooks,
          showBack: true,
          onBackPressed: () => context.pop(),
        ),

        // Body
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            // The state views centre inside the space left by the app bar.
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<MaktabaMyBooksCubit, MaktabaMyBooksState>(
              builder: (context, state) => switch (state) {
                MaktabaMyBooksLoaded(:final books) =>
                  books.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppStateView(
                            icon: AppIcons.maktabaDownload,
                            title: AppStrings.maktabaMyBooksEmpty,
                            message: AppStrings.maktabaMyBooksEmptyHint,
                            fillHeight: fillHeight,
                          ),
                        )
                      : SliverMainAxisGroup(
                          slivers: [
                            // Count
                            SliverPadding(
                              padding: EdgeInsets.only(
                                left: AppSize.p16,
                                right: AppSize.p16,
                                top: AppSize.p12,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: Text(
                                  AppStrings.maktabaBooksCount(books.length),
                                  style: AppTextStyles.font12W500Secondary(
                                    context,
                                  ),
                                ),
                              ),
                            ),

                            // Covers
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
                                    _openBook(context, book),
                                  ),
                                );
                              },
                            ),
                            SliverToBoxAdapter(
                              child: AppGap.h(AppSize.sbp),
                            ),
                          ],
                        ),
                MaktabaMyBooksError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () => unawaited(
                      context.read<MaktabaMyBooksCubit>().load(),
                    ),
                    fillHeight: fillHeight,
                  ),
                ),
                // The list is read from the device: it is already in place when
                // the books were resolved this session, and otherwise fills in
                // as soon as the local index is ready, without a loading view.
                MaktabaMyBooksInitial() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: SizedBox.shrink(),
                ),
              },
            );
          },
        ),
      ],
    ),
  );
}

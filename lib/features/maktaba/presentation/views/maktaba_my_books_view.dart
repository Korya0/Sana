import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_my_books_grid.dart';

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
                      : MaktabaMyBooksGrid(
                          books: books,
                          onBookPressed: (book) =>
                              unawaited(_openBook(context, book)),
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
                // No loading view: the list fills in from local data.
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

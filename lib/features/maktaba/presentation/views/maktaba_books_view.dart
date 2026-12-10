import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_books_loaded_body.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_books_sort_action.dart';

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

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(
        AppConstants.maktabaScrollCacheExtent,
      ),
      slivers: [
        // Header
        CommonSliverAppBar(
          title: maktabaCategoryTitle(categoryKey),
          showBack: true,
          onBackPressed: () => context.pop(),
          actions: const [MaktabaBooksSortAction()],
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
                  MaktabaBooksLoadedBody(
                    books: books,
                    totalBooks: totalBooks,
                    query: query,
                    onQueryChanged: context.read<MaktabaBooksCubit>().setQuery,
                    onBookPressed: (book) => unawaited(
                      MaktabaNavigation.openBook(context, book),
                    ),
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
                MaktabaBooksLoading() => const MaktabaCoverGridSkeleton(
                  showFilter: true,
                ),
              },
            );
          },
        ),
      ],
    ),
  );
}

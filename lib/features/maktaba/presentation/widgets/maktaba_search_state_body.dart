import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_search_results_body.dart';

class MaktabaSearchStateBody extends StatelessWidget {
  const MaktabaSearchStateBody({
    required this.state,
    required this.fillHeight,
    required this.onBookPressed,
    super.key,
  });

  final MaktabaSearchState state;
  final double fillHeight;
  final void Function(BookEntity book) onBookPressed;

  @override
  Widget build(BuildContext context) => switch (state) {
    MaktabaSearchLoaded(:final results) => MaktabaSearchResultsBody(
      results: results,
      onBookPressed: onBookPressed,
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
        onRetry: () => unawaited(context.read<MaktabaSearchCubit>().retry()),
        fillHeight: fillHeight,
      ),
    ),
    MaktabaSearchLoading() => const MaktabaCoverGridSkeleton(),
    MaktabaSearchInitial() => SliverFillRemaining(
      hasScrollBody: false,
      child: AppStateView(
        icon: AppIcons.search,
        title: AppStrings.maktabaSearch,
        message: AppStrings.maktabaSearchIntro,
        fillHeight: fillHeight,
      ),
    ),
  };
}

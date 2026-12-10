import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_home_actions.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_home_loaded_body.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_home_route_refresh.dart';

class MaktabaHomeView extends StatelessWidget {
  const MaktabaHomeView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaHomeCubit>(
    create: (_) {
      final cubit = sl<MaktabaHomeCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const MaktabaHomeRouteRefresh(child: _MaktabaHomeContent()),
  );
}

class _MaktabaHomeContent extends StatelessWidget {
  const _MaktabaHomeContent();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(
        AppConstants.maktabaScrollCacheExtent,
      ),
      slivers: [
        // Header
        CommonSliverAppBar(
          title: AppStrings.maktabaFullTitle,
          showBack: true,
          onBackPressed: () => context.pop(),
          actions: [
            MaktabaHomeActions(
              onSettingsPressed: () => unawaited(openMaktabaSettings(context)),
            ),
          ],
        ),

        // Body
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            // Pass the real remaining extent to the state views so they centre
            // below the app bar instead of inflating the outer scroll.
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<MaktabaHomeCubit, MaktabaHomeState>(
              builder: (context, state) => switch (state) {
                MaktabaHomeLoaded(
                  :final categories,
                  :final totalBooks,
                  :final recentBooks,
                  :final showTotalCard,
                ) =>
                  MaktabaHomeLoadedBody(
                    categories: categories,
                    totalBooks: totalBooks,
                    recentBooks: recentBooks,
                    showTotalCard: showTotalCard,
                    onHideTotal: () => unawaited(hideMaktabaTotalCard(context)),
                  ),
                MaktabaHomeError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () =>
                        unawaited(context.read<MaktabaHomeCubit>().load()),
                    fillHeight: fillHeight,
                  ),
                ),
                MaktabaHomeInitial() ||
                MaktabaHomeLoading() => const MaktabaHomeSkeleton(),
              },
            );
          },
        ),
      ],
    ),
  );
}

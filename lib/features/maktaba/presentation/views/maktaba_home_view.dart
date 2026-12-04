import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_category_tile.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';

class MaktabaHomeView extends StatelessWidget {
  const MaktabaHomeView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaHomeCubit>(
    create: (_) {
      final cubit = sl<MaktabaHomeCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _MaktabaHomeRouteRefresh(
      child: _MaktabaHomeContent(),
    ),
  );
}

// Refreshes the home in place whenever a pushed route (books list, details,
// reader, settings) pops back, so a just-read book reaches the recent row.
class _MaktabaHomeRouteRefresh extends StatefulWidget {
  const _MaktabaHomeRouteRefresh({required this.child});

  final Widget child;

  @override
  State<_MaktabaHomeRouteRefresh> createState() =>
      _MaktabaHomeRouteRefreshState();
}

class _MaktabaHomeRouteRefreshState extends State<_MaktabaHomeRouteRefresh>
    with RouteAware {
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || route == _route) return;
    _unsubscribe();
    _route = route;
    AppRouteObserver.instance.subscribe(this, route);
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  @override
  void didPopNext() {
    unawaited(context.read<MaktabaHomeCubit>().load());
  }

  void _unsubscribe() {
    final route = _route;
    if (route != null) AppRouteObserver.instance.unsubscribe(this);
    _route = null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _MaktabaHomeContent extends StatelessWidget {
  const _MaktabaHomeContent();

  Future<void> _openSettings(BuildContext context) async {
    await context.push(AppRoutes.maktabaSettingsView);
    if (!context.mounted) return;
    unawaited(context.read<MaktabaHomeCubit>().load());
  }

  // Removes the total-books card for good and reports a failed save
  Future<void> _hideTotalCard(BuildContext context) async {
    final hidden = await context.read<MaktabaHomeCubit>().hideTotalCard();
    if (!context.mounted || hidden) return;
    AppToast.show(
      context,
      AppStrings.maktabaSettingsSaveError,
      type: AppToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Header
        CommonSliverAppBar(
          title: AppStrings.maktabaFullTitle,
          showBack: true,
          onBackPressed: () => context.pop(),
          actions: [
            AppIconButton(
              icon: AppIcons.search,
              tooltip: AppStrings.maktabaSearch,
              onPressed: () => context.push(AppRoutes.maktabaSearchView),
            ),
            AppIconButton(
              icon: AppIcons.settings,
              tooltip: AppStrings.maktabaSettings,
              onPressed: () => unawaited(_openSettings(context)),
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
                  SliverMainAxisGroup(
                    slivers: [
                      if (showTotalCard)
                        SliverPadding(
                          padding: EdgeInsets.only(
                            left: AppSize.p16,
                            right: AppSize.p16,
                            top: AppSize.p8,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: _MaktabaHeroCard(
                              totalBooks: totalBooks,
                              onHide: () => unawaited(_hideTotalCard(context)),
                            ),
                          ),
                        ),

                      // My books — every downloaded text
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p12,
                        ),
                        sliver: const SliverToBoxAdapter(
                          child: _MaktabaMyBooksCard(),
                        ),
                      ),

                      // Recently opened books — hidden while empty
                      if (recentBooks.isNotEmpty) ...[
                        SliverPadding(
                          padding: EdgeInsets.only(
                            left: AppSize.p16,
                            right: AppSize.p16,
                            top: AppSize.p16,
                          ),
                          sliver: const SliverToBoxAdapter(
                            child: AppSectionHeader(
                              title: AppStrings.maktabaContinueReading,
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.only(
                            left: AppSize.p16,
                            right: AppSize.p16,
                            top: AppSize.p12,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: _MaktabaRecentRow(books: recentBooks),
                          ),
                        ),
                      ],

                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p16,
                        ),
                        sliver: const SliverToBoxAdapter(
                          child: AppSectionHeader(
                            title: AppStrings.maktabaSections,
                          ),
                        ),
                      ),
                      AppSliverList(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p12,
                        ),
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => AppGap.h(AppSize.p8),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          return MaktabaCategoryTile(
                            category: category,
                            onPressed: () => context.push(
                              AppRoutes.maktabaBooksPath(category.category),
                            ),
                          );
                        },
                      ),
                      SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
                    ],
                  ),
                MaktabaHomeError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () => unawaited(
                      context.read<MaktabaHomeCubit>().load(),
                    ),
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

class _MaktabaHeroCard extends StatelessWidget {
  const _MaktabaHeroCard({required this.totalBooks, required this.onHide});

  final int totalBooks;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    child: Row(
      children: [
        // Library mark
        Container(
          width: AppSize.w52,
          height: AppSize.w52,
          decoration: BoxDecoration(
            color: context.color.surfaceBrand,
            borderRadius: BorderRadius.circular(AppSize.r16),
          ),
          child: Icon(
            AppIcons.maktaba,
            size: AppSize.icon24,
            color: context.color.iconBrand,
          ),
        ),
        AppGap.w(AppSize.p12),

        // Total and explanation
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.maktabaTotalBooks(totalBooks),
                style: AppTextStyles.font20W700Primary(context),
              ),
              AppGap.h(AppSize.p4),
              Text(
                AppStrings.maktabaHomeIntro,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),

        // Delete the card for good
        AppIconButton(
          icon: AppIcons.close,
          size: AppSize.icon20,
          tooltip: AppStrings.close,
          onPressed: onHide,
        ),
      ],
    ),
  );
}

// Entry to «كتبي», the list of every downloaded book
class _MaktabaMyBooksCard extends StatelessWidget {
  const _MaktabaMyBooksCard();

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.zero,
    child: AppPressable(
      onPressed: () => context.push(AppRoutes.maktabaMyBooksView),
      semanticLabel: AppStrings.maktabaMyBooks,
      excludeChildSemantics: true,
      child: Padding(
        padding: EdgeInsets.all(AppSize.p12),
        child: Row(
          children: [
            // Download mark
            Container(
              width: AppSize.w40,
              height: AppSize.w40,
              decoration: BoxDecoration(
                color: context.color.surfaceBrand,
                borderRadius: BorderRadius.circular(AppSize.r12),
              ),
              child: Icon(
                AppIcons.maktabaDownload,
                size: AppSize.icon20,
                color: context.color.iconBrand,
              ),
            ),
            AppGap.w(AppSize.p12),

            // Title and explanation
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.maktabaMyBooks,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  AppGap.h(AppSize.p2),
                  Text(
                    AppStrings.maktabaMyBooksSubtitle,
                    maxLines: AppConstants.maxTwoLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12W500Secondary(context),
                  ),
                ],
              ),
            ),
            AppGap.w(AppSize.p8),
            Icon(
              AppIcons.arrowForward,
              size: AppSize.icon20,
              color: context.color.iconNeutral,
            ),
          ],
        ),
      ),
    ),
  );
}

// Horizontal row of the most recent covers. It scrolls horizontally so the
// home can show more titles without turning the section into a grid.
class _MaktabaRecentRow extends StatelessWidget {
  const _MaktabaRecentRow({required this.books});

  final List<BookEntity> books;

  @override
  Widget build(BuildContext context) {
    final visible = books.take(AppConstants.maktabaRecentBooksLimit).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var index = 0; index < visible.length; index++) ...[
            if (index > 0) AppGap.w(AppSize.p8),
            SizedBox(
              width: AppSize.w88,
              child: AspectRatio(
                aspectRatio: AppConstants.maktabaCoverAspectRatio,
                child: MaktabaCoverCard(
                  book: visible[index],
                  onPressed: () => unawaited(
                    MaktabaNavigation.openBook(context, visible[index]),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

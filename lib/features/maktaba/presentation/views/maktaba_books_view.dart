import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/core/widgets/layout/app_content_width.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_entry.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_filter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_sheets.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_row.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';

/// The books screen («فهرس»): a search field, one selection at a time
/// («كتبي», «الكل», then the categories) and the books under it.
class MaktabaBooksView extends StatelessWidget {
  const MaktabaBooksView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaBooksCubit>(
    create: (_) => sl<MaktabaBooksCubit>()..load(),
    child: const _MaktabaBooksContent(),
  );
}

class _MaktabaBooksContent extends StatelessWidget {
  const _MaktabaBooksContent();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        AppStrings.maktabaTitle,
        style: AppTextStyles.font16W700Primary(context),
      ),
      centerTitle: false,
    ),
    body: BlocBuilder<MaktabaBooksCubit, MaktabaBooksState>(
      builder: (context, state) => switch (state) {
        MaktabaBooksLoading() => const _MaktabaBooksSkeletonBody(),
        MaktabaBooksError(:final message) => CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: true,
              child: AppStateView.error(
                message: message,
                onRetry: () => context.read<MaktabaBooksCubit>().retry(),
              ),
            ),
          ],
        ),
        MaktabaBooksLoaded(:final entries, :final filter) =>
          _MaktabaBooksLoadedBody(entries: entries, filter: filter),
      },
    ),
  );
}

class _MaktabaBooksSkeletonBody extends StatelessWidget {
  const _MaktabaBooksSkeletonBody();

  @override
  Widget build(BuildContext context) => CustomScrollView(
    physics: const NeverScrollableScrollPhysics(),
    slivers: [
      SliverPadding(
        padding: AppSize.shp.copyWith(top: AppSize.stp),
        sliver: const SliverToBoxAdapter(child: MaktabaBooksSkeleton()),
      ),
    ],
  );
}

class _MaktabaBooksLoadedBody extends StatelessWidget {
  const _MaktabaBooksLoadedBody({required this.entries, required this.filter});

  final List<MaktabaBookEntry> entries;
  final MaktabaBooksFilter filter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MaktabaBooksCubit>();
    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: AppSize.shp.copyWith(top: AppSize.stp),
            sliver: SliverToBoxAdapter(
              child: AppContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Search, scoped to the selected category
                    AppTextField(
                      hint: AppStrings.maktabaSearchHint,
                      leading: Icon(
                        AppIcons.maktabaSearch,
                        size: AppSize.icon20,
                        color: context.color.iconSecondary,
                      ),
                      onChanged: cubit.search,
                    ),
                    AppGap.h(AppSize.p12),

                    // One selection at a time
                    _MaktabaFilterChips(filter: filter),
                    AppGap.h(AppSize.p12),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Books
        if (entries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: true,
            child: AppStateView.empty(
              title: filter.isStarted
                  ? AppStrings.maktabaNoStartedBooks
                  : AppStrings.maktabaNoBooks,
            ),
          )
        else
          SliverPadding(
            padding: AppSize.shp,
            sliver: SliverList.builder(
              itemCount: entries.length,
              itemBuilder: (context, index) => AppContentWidth(
                child: _MaktabaBooksRow(entry: entries[index]),
              ),
            ),
          ),

        // Bottom clearance inside the scroll extent
        SliverPadding(
          padding: EdgeInsets.only(bottom: AppSize.sbp + context.bottomPadding),
          sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
        ),
      ],
    );
  }
}

class _MaktabaFilterChips extends StatelessWidget {
  const _MaktabaFilterChips({required this.filter});

  final MaktabaBooksFilter filter;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MaktabaBooksCubit, MaktabaBooksState>(
        buildWhen: (previous, current) =>
            current is MaktabaBooksLoaded && previous is MaktabaBooksLoaded
            ? previous.filter != current.filter
            : current is MaktabaBooksLoaded,
        builder: (context, state) {
          final categories = state is MaktabaBooksLoaded
              ? state.categories
              : const [];
          final cubit = context.read<MaktabaBooksCubit>();
          final filters = <MaktabaBooksFilter>[
            const MaktabaBooksFilter.started(),
            const MaktabaBooksFilter.all(),
            for (final category in categories)
              MaktabaBooksFilter.category(category.category),
          ];
          // One row that scrolls sideways: every chip keeps its intrinsic
          // width, so no label is cut, and the row never grows taller than the
          // chips themselves.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var index = 0; index < filters.length; index++) ...[
                  if (index > 0) AppGap.w(AppSize.p8),
                  _MaktabaFilterChip(
                    label: switch (filters[index].scope) {
                      MaktabaBooksScope.started => AppStrings.maktabaMyBooks,
                      MaktabaBooksScope.all => AppStrings.maktabaAllBooks,
                      MaktabaBooksScope.category => maktabaCategoryTitle(
                        filters[index].categoryKey ?? '',
                      ),
                    },
                    isSelected: filters[index] == filter,
                    onPressed: () => cubit.select(filters[index]),
                  ),
                ],
              ],
            ),
          );
        },
      );
}

class _MaktabaFilterChip extends StatelessWidget {
  const _MaktabaFilterChip({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: AppPressable(
      onPressed: onPressed,
      semanticLabel: label,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: AppSize.p12,
          vertical: AppSize.p6,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? context.color.surfaceSelected
              : context.color.secondaryScaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppSize.r8),
          border: Border.all(
            color: isSelected
                ? context.color.borderBrand
                : context.color.dividerColor,
            width: AppSize.borderWidth,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: isSelected
              ? AppTextStyles.font12W700Brand(context)
              : AppTextStyles.font12W500Secondary(context),
        ),
      ),
    ),
  );
}

class _MaktabaBooksRow extends StatelessWidget {
  const _MaktabaBooksRow({required this.entry});

  final MaktabaBookEntry entry;

  @override
  Widget build(BuildContext context) {
    final BookEntity book = entry.book;
    return MaktabaBookRow(
      book: book,
      progress: entry.progress > 0 ? entry.progress : null,
      onPressed: () => MaktabaNavigation.openReader(context, book),
      onCoverPressed: () => unawaited(_openDetails(context, book)),
    );
  }
}

Future<void> _openDetails(BuildContext context, BookEntity book) async {
  final MaktabaReaderChapter? chapter = await MaktabaSheets.showDetails(
    context,
    book.id,
  );
  if (chapter == null || !context.mounted) return;
  await MaktabaNavigation.openReader(
    context,
    book,
    section: chapter.name,
    sectionNumber: chapter.number,
  );
}

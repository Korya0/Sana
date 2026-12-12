import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/core/widgets/states/app_state_strip.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_entry.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_sheets.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_row.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';

/// The library's entry on the main home: one card holding the books the user
/// is reading (or suggestions when none was started), then the two shortcuts.
///
/// The list scrolls inside the card and its last visible row is cut off by a
/// fade, so it is obvious there is more without a scrollbar.
class MaktabaHomeCard extends StatelessWidget {
  const MaktabaHomeCard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider<MaktabaContinueReadingCubit>(
        create: (_) => sl<MaktabaContinueReadingCubit>()..load(),
        child: const _MaktabaHomeCardContent(),
      );
}

class _MaktabaHomeCardContent extends StatelessWidget {
  const _MaktabaHomeCardContent();

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: double.infinity,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title
        Row(
          children: [
            Icon(
              AppIcons.maktaba,
              size: AppSize.icon20,
              color: context.color.iconBrand,
            ),
            AppGap.w(AppSize.p8),
            Expanded(
              child: Text(
                AppStrings.maktabaTitle,
                textAlign: TextAlign.start,
                style: AppTextStyles.font16W700Primary(context),
              ),
            ),
          ],
        ),
        AppGap.h(AppSize.p8),

        // Books
        BlocBuilder<MaktabaContinueReadingCubit, MaktabaContinueReadingState>(
          builder: (context, state) => switch (state) {
            MaktabaContinueReadingLoading() => const MaktabaHomeCardSkeleton(),
            MaktabaContinueReadingError(:final message) => AppStateStrip(
              message: message,
              onRetry: () => context.read<MaktabaContinueReadingCubit>().load(),
            ),
            MaktabaContinueReadingLoaded(:final started, :final suggestions)
                when started.isEmpty && suggestions.isEmpty =>
              const AppStateView.empty(
                title: AppStrings.maktabaNoStartedBooks,
                variant: AppStateVariant.inline,
              ),
            MaktabaContinueReadingLoaded(:final started, :final suggestions) =>
              _MaktabaCardList(
                entries: started.isNotEmpty ? started : suggestions,
                isStarted: started.isNotEmpty,
              ),
          },
        ),
        AppGap.h(AppSize.p8),

        // Shortcuts: فهرس and فواصل only
        Row(
          children: [
            Expanded(
              child: AppTextButton(
                label: AppStrings.maktabaIndex,
                icon: AppIcons.list,
                isExpanded: true,
                onPressed: () => MaktabaNavigation.openBooks(context),
              ),
            ),
            AppGap.w(AppSize.p8),
            Expanded(
              child: AppTextButton(
                label: AppStrings.maktabaBookmarks,
                icon: AppIcons.bookmark,
                isExpanded: true,
                onPressed: () => unawaited(openMaktabaBookmarks(context)),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

// Opens the bookmarks sheet and follows the picked bookmark.
Future<void> openMaktabaBookmarks(BuildContext context) async {
  final bookmark = await MaktabaSheets.showBookmarks(context);
  if (bookmark == null || !context.mounted) return;
  await MaktabaNavigation.openBookmark(context, bookmark);
}

// The scrolling list inside the card, with a fade under the cut-off row.
class _MaktabaCardList extends StatelessWidget {
  const _MaktabaCardList({required this.entries, required this.isStarted});

  final List<MaktabaBookEntry> entries;
  final bool isStarted;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // A row is the cover plus its vertical padding.
      final rowHeight = AppSize.h75 + (AppSize.p8 * 2);
      final visibleHeight = rowHeight * AppConstants.maktabaHomeCardVisibleRows;
      return SizedBox(
        height: visibleHeight,
        child: ShaderMask(
          // Fade the bottom edge so the cut-off row reads as scrollable.
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              context.color.secondaryScaffoldBackgroundColor,
              context.color.secondaryScaffoldBackgroundColor,
              context.color.secondaryScaffoldBackgroundColor.withValues(
                alpha: AppConstants.opacityTransparent,
              ),
            ],
            stops: const [0, 0.72, 1],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: entries.length,
            itemBuilder: (context, index) => _MaktabaCardRow(
              entry: entries[index],
              isStarted: isStarted,
            ),
          ),
        ),
      );
    },
  );
}

class _MaktabaCardRow extends StatelessWidget {
  const _MaktabaCardRow({required this.entry, required this.isStarted});

  final MaktabaBookEntry entry;
  final bool isStarted;

  @override
  Widget build(BuildContext context) {
    final BookEntity book = entry.book;
    return MaktabaBookRow(
      book: book,
      progress: isStarted ? entry.progress : null,
      onPressed: () => MaktabaNavigation.openReader(context, book),
      onCoverPressed: () => unawaited(_openDetails(context, book)),
      onLongPress: isStarted
          ? () => unawaited(_confirmRemove(context, book))
          : null,
    );
  }
}

Future<void> _openDetails(BuildContext context, BookEntity book) async {
  final chapter = await MaktabaSheets.showDetails(context, book.id);
  if (chapter == null || !context.mounted) return;
  await MaktabaNavigation.openReader(
    context,
    book,
    section: chapter.name,
    sectionNumber: chapter.number,
  );
}

// A long press forgets a started book, after a confirmation.
Future<void> _confirmRemove(BuildContext context, BookEntity book) async {
  final confirmed = await CustomConfirmationDialog.show(
    context: context,
    title: AppStrings.maktabaRemoveStartedDialogTitle,
    message: AppStrings.maktabaRemoveStartedMessage(book.title),
    confirmText: AppStrings.maktabaRemove,
    cancelText: AppStrings.cancel,
  );
  if (confirmed != true || !context.mounted) return;
  await context.read<MaktabaContinueReadingCubit>().remove(book.id);
}

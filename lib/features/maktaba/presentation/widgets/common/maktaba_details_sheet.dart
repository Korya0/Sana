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
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_sheet_body.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_contents_tree.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_cover.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_fold_button.dart';

/// The book details sheet: «طي», the book header, then its contents tree.
/// Picking a chapter closes the sheet with it, so the caller opens the reader
/// at that chapter.
class MaktabaDetailsSheet extends StatelessWidget {
  const MaktabaDetailsSheet({required this.bookId, super.key});

  final String bookId;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaBookDetailsCubit>(
    create: (_) => sl<MaktabaBookDetailsCubit>()..load(bookId),
    child: const _MaktabaDetailsContent(),
  );
}

class _MaktabaDetailsContent extends StatelessWidget {
  const _MaktabaDetailsContent();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: AppSize.p12,
      end: AppSize.p12,
      top: AppSize.p4,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MaktabaSheetFoldButton(),
        Flexible(
          child: BlocBuilder<MaktabaBookDetailsCubit, MaktabaBookDetailsState>(
            builder: (context, state) => switch (state) {
              MaktabaBookDetailsLoading() => Padding(
                padding: EdgeInsets.all(AppSize.p24),
                child: const Center(child: CircularProgressIndicator()),
              ),
              MaktabaBookDetailsError(:final message) => AppStateView.error(
                message: message,
                variant: AppStateVariant.sheet,
                onRetry: () => context.read<MaktabaBookDetailsCubit>().retry(),
              ),
              MaktabaBookDetailsLoaded(:final book, :final groups) =>
                _MaktabaDetailsBody(book: book, groups: groups),
            },
          ),
        ),
      ],
    ),
  );
}

class _MaktabaDetailsBody extends StatelessWidget {
  const _MaktabaDetailsBody({required this.book, required this.groups});

  final BookEntity book;
  final List<MaktabaContentsGroup> groups;

  @override
  Widget build(BuildContext context) => AppSheetBody(
    children: [
      _MaktabaDetailsHeader(book: book),
      if (groups.any((group) => group.chapters.isNotEmpty))
        _MaktabaContentsTree(groups: groups)
      else
        const AppStateView.empty(
          title: AppStrings.maktabaNoSections,
          variant: AppStateVariant.sheet,
        ),
      _MaktabaDetailsSources(book: book),
    ],
  );
}

// Cover, title, author and death year.
class _MaktabaDetailsHeader extends StatelessWidget {
  const _MaktabaDetailsHeader({required this.book});

  final BookEntity book;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: AppSize.w64,
        height: AppSize.h88,
        child: MaktabaBookCover(book: book),
      ),
      AppGap.w(AppSize.p12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              book.title,
              maxLines: AppConstants.maxTwoLines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
              style: AppTextStyles.font16W700Primary(context),
            ),
            if (book.author.isNotEmpty) ...[
              AppGap.h(AppSize.p4),
              Text(
                book.author,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: AppTextStyles.font14W500Secondary(context),
              ),
            ],
            if (book.authorDeathYear > 0) ...[
              AppGap.h(AppSize.p2),
              Text(
                AppStrings.maktabaAuthorDeath(book.authorDeathYear),
                textAlign: TextAlign.start,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
            AppGap.h(AppSize.p4),
            Text(
              maktabaCategoryTitle(book.categoryKey),
              textAlign: TextAlign.start,
              style: AppTextStyles.font12W700Brand(context),
            ),
          ],
        ),
      ),
    ],
  );
}

// Expandable sections, each holding its chapters with their counts.
class _MaktabaContentsTree extends StatefulWidget {
  const _MaktabaContentsTree({required this.groups});

  final List<MaktabaContentsGroup> groups;

  @override
  State<_MaktabaContentsTree> createState() => _MaktabaContentsTreeState();
}

class _MaktabaContentsTreeState extends State<_MaktabaContentsTree> {
  late final Set<String> _expanded = {
    // Open the section the reader is inside, so the tree lands on it.
    for (final group in widget.groups)
      if (group.hasActive) group.key,
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        AppStrings.maktabaSectionsTitle,
        textAlign: TextAlign.start,
        style: AppTextStyles.font14W700Primary(context),
      ),
      AppGap.h(AppSize.p8),
      for (final group in widget.groups) ...[
        _MaktabaGroupRow(
          group: group,
          isExpanded: _expanded.contains(group.key),
          onToggle: () => setState(() {
            if (!_expanded.remove(group.key)) _expanded.add(group.key);
          }),
        ),
        if (_expanded.contains(group.key))
          for (final chapter in group.chapters)
            _MaktabaChapterRow(
              chapter: chapter,
              isActive: chapter.key == group.activeKey,
            ),
      ],
    ],
  );
}

class _MaktabaGroupRow extends StatelessWidget {
  const _MaktabaGroupRow({
    required this.group,
    required this.isExpanded,
    required this.onToggle,
  });

  final MaktabaContentsGroup group;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onToggle,
    semanticLabel: group.title,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: AppSize.p8),
      child: Row(
        children: [
          Icon(
            isExpanded ? AppIcons.dropdown : AppIcons.arrowForward,
            size: AppSize.icon16,
            color: context.color.iconSecondary,
          ),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Text(
              group.title,
              maxLines: AppConstants.maxTwoLines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
              style: AppTextStyles.font14W700Primary(context),
            ),
          ),
          AppGap.w(AppSize.p8),
          Text(
            AppStrings.maktabaChaptersCount(group.chapters.length),
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ],
      ),
    ),
  );
}

class _MaktabaChapterRow extends StatelessWidget {
  const _MaktabaChapterRow({required this.chapter, required this.isActive});

  final MaktabaReaderChapter chapter;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final style = isActive
        ? AppTextStyles.font14W700Brand(context)
        : AppTextStyles.font14W500Primary(context);
    return AppPressable(
      onPressed: () => context.popOnce<MaktabaReaderChapter>(chapter),
      semanticLabel: chapter.title,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSize.p24,
          top: AppSize.p6,
          bottom: AppSize.p6,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                chapter.title,
                maxLines: AppConstants.maxTwoLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: style,
              ),
            ),
            if (chapter.count > 0) ...[
              AppGap.w(AppSize.p8),
              Text(
                '${chapter.count}',
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Source and license belong to the details sheet only.
class _MaktabaDetailsSources extends StatelessWidget {
  const _MaktabaDetailsSources({required this.book});

  final BookEntity book;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        AppStrings.maktabaInfoSource(book.source),
        textAlign: TextAlign.start,
        style: AppTextStyles.font12W500Secondary(context),
      ),
      AppGap.h(AppSize.p2),
      Text(
        AppStrings.maktabaInfoLicense(book.license),
        textAlign: TextAlign.start,
        style: AppTextStyles.font12W500Secondary(context),
      ),
    ],
  );
}

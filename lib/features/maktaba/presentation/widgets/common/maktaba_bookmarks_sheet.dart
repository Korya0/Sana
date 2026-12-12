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
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_sheet_body.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_fold_button.dart';

/// «فواصل»: «طي», then the last read place as «أكمل قراءة», then the saved
/// bookmarks grouped by book. Picking one closes the sheet with it.
class MaktabaBookmarksSheet extends StatelessWidget {
  const MaktabaBookmarksSheet({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaBookmarksCubit>(
    create: (_) => sl<MaktabaBookmarksCubit>()..load(),
    child: const _MaktabaBookmarksContent(),
  );
}

class _MaktabaBookmarksContent extends StatelessWidget {
  const _MaktabaBookmarksContent();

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
          child: BlocBuilder<MaktabaBookmarksCubit, MaktabaBookmarksState>(
            builder: (context, state) => switch (state) {
              MaktabaBookmarksLoading() => Padding(
                padding: EdgeInsets.all(AppSize.p24),
                child: const Center(child: CircularProgressIndicator()),
              ),
              MaktabaBookmarksError(:final message) => AppStateView.error(
                message: message,
                variant: AppStateVariant.sheet,
                onRetry: () => context.read<MaktabaBookmarksCubit>().load(),
              ),
              MaktabaBookmarksLoaded(:final groups, :final resume) =>
                AppSheetBody(
                  children: [
                    if (resume != null) _MaktabaResumeCard(entry: resume),
                    if (groups.isEmpty)
                      const AppStateView.empty(
                        title: AppStrings.maktabaBookmarksEmpty,
                        message: AppStrings.maktabaBookmarksHint,
                        variant: AppStateVariant.sheet,
                      )
                    else
                      for (final group in groups)
                        _MaktabaBookmarkGroupTile(group: group),
                  ],
                ),
            },
          ),
        ),
      ],
    ),
  );
}

// «أكمل قراءة»: resumes the last saved position.
class _MaktabaResumeCard extends StatelessWidget {
  const _MaktabaResumeCard({required this.entry});

  final MaktabaResumeEntry entry;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: () => context.popOnce<MaktabaBookmarkEntity>(
      MaktabaBookmarkEntity(
        bookId: entry.book.id,
        bookTitle: entry.book.title,
        pageNumber: 0,
        offset: entry.position.offset,
        section: entry.position.section,
        sectionNumber: entry.position.sectionNumber,
      ),
    ),
    semanticLabel: AppStrings.maktabaContinueReading,
    child: AppInsetCard(
      width: double.infinity,
      child: Row(
        children: [
          Icon(
            AppIcons.play,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.maktabaContinueReading,
                  textAlign: TextAlign.start,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                AppGap.h(AppSize.p2),
                Text(
                  entry.book.title,
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// One book's bookmarks, expandable like the contents tree.
class _MaktabaBookmarkGroupTile extends StatefulWidget {
  const _MaktabaBookmarkGroupTile({required this.group});

  final MaktabaBookmarkGroup group;

  @override
  State<_MaktabaBookmarkGroupTile> createState() =>
      _MaktabaBookmarkGroupTileState();
}

class _MaktabaBookmarkGroupTileState extends State<_MaktabaBookmarkGroupTile> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      AppPressable(
        onPressed: () => setState(() => _isExpanded = !_isExpanded),
        semanticLabel: widget.group.bookTitle,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSize.p8),
          child: Row(
            children: [
              Icon(
                _isExpanded ? AppIcons.dropdown : AppIcons.arrowForward,
                size: AppSize.icon16,
                color: context.color.iconSecondary,
              ),
              AppGap.w(AppSize.p8),
              Expanded(
                child: Text(
                  widget.group.bookTitle,
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: AppTextStyles.font14W700Primary(context),
                ),
              ),
              AppGap.w(AppSize.p8),
              Text(
                '${widget.group.bookmarks.length}',
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
      ),
      if (_isExpanded)
        for (final bookmark in widget.group.bookmarks)
          _MaktabaBookmarkRow(bookmark: bookmark),
    ],
  );
}

class _MaktabaBookmarkRow extends StatelessWidget {
  const _MaktabaBookmarkRow({required this.bookmark});

  final MaktabaBookmarkEntity bookmark;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: AppPressable(
          onPressed: () => context.popOnce<MaktabaBookmarkEntity>(bookmark),
          semanticLabel: AppStrings.maktabaBookmarkPage(bookmark.pageNumber),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSize.p24,
              top: AppSize.p8,
              bottom: AppSize.p8,
            ),
            child: Row(
              children: [
                Icon(
                  AppIcons.bookmark,
                  size: AppSize.icon16,
                  color: context.color.iconBrand,
                ),
                AppGap.w(AppSize.p8),
                Expanded(
                  child: Text(
                    AppStrings.maktabaBookmarkPage(bookmark.pageNumber),
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                    style: AppTextStyles.font14W500Primary(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      AppIconButton(
        icon: AppIcons.delete,
        tooltip: AppStrings.delete,
        onPressed: () => context.read<MaktabaBookmarksCubit>().remove(bookmark),
      ),
    ],
  );
}

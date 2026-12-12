import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_end_of_book.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_desk.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_document_cache.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page_body.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_skeleton.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_typography.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_sheets.dart';

/// The reader: paper pages of the open book, a toolbar that a tap reveals and
/// hides, and two ways in: the saved position and an explicit chapter.
class MaktabaReaderView extends StatelessWidget {
  const MaktabaReaderView({
    required this.bookId,
    super.key,
    this.section,
    this.sectionNumber,
    this.offset,
  });

  final String bookId;
  final String? section;
  final int? sectionNumber;
  final double? offset;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaReaderCubit>(
    create: (_) {
      final cubit = sl<MaktabaReaderCubit>();
      unawaited(
        cubit.load(
          bookId,
          section: section,
          sectionNumber: sectionNumber,
          offset: offset,
        ),
      );
      return cubit;
    },
    child: DefaultTextStyle.merge(
      // The reader has no Scaffold, so it sits under the app-level fallback
      // text style, which underlines text in yellow. Clear the decoration for
      // every label here without touching size or spacing.
      style: const TextStyle(
        decoration: TextDecoration.none,
        decorationColor: Colors.transparent,
      ),
      child: const _MaktabaReaderContent(),
    ),
  );
}

class _MaktabaReaderContent extends StatefulWidget {
  const _MaktabaReaderContent();

  @override
  State<_MaktabaReaderContent> createState() => _MaktabaReaderContentState();
}

class _MaktabaReaderContentState extends State<_MaktabaReaderContent> {
  final ScrollController _scrollController = ScrollController();
  final MaktabaReaderDocumentCache _documentCache =
      MaktabaReaderDocumentCache();

  bool _isToolbarVisible = false;
  double _currentOffset = 0;
  int _currentPage = 0;
  Object? _appliedDocumentKey;
  Object? _contentKey;
  double? _pendingJump;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MaktabaReaderCubit, MaktabaReaderState>(
        builder: (context, state) {
          final palette = context.readerColors;
          return switch (state) {
            MaktabaReaderLoading() => _MaktabaReaderFrame(
              palette: palette,
              child: MaktabaReaderSkeleton(palette: palette),
            ),
            MaktabaReaderError(:final message) => _MaktabaReaderFrame(
              palette: palette,
              child: AppStateView.error(
                message: message,
                onRetry: () => context.read<MaktabaReaderCubit>().retry(),
              ),
            ),
            MaktabaReaderLoaded() => _buildLoaded(context, state, palette),
          };
        },
      );

  Widget _buildLoaded(
    BuildContext context,
    MaktabaReaderLoaded state,
    MaktabaReaderColors palette,
  ) {
    _syncContent(state);
    final typography = MaktabaReaderTypography.of(state.fontSize, palette);
    return LayoutBuilder(
      builder: (context, constraints) {
        final pageSize = MaktabaPaperMetrics.paperSize(
          Size(constraints.maxWidth, constraints.maxHeight),
        );
        final document = _documentFor(state, pageSize, typography);
        _applyDocument(document, pageSize);
        return Stack(
          children: [
            Positioned.fill(
              child: MaktabaReaderDesk(
                palette: palette,
                child: AppPressable(
                  onPressed: _toggleToolbar,
                  semanticButton: false,
                  fadeOpacity: AppConstants.opacityFull,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) =>
                        _onScroll(notification, document, pageSize),
                    child: _buildPages(
                      context,
                      state,
                      palette,
                      typography,
                      document,
                      pageSize,
                    ),
                  ),
                ),
              ),
            ),
            _MaktabaReaderToolbar(
              isVisible: _isToolbarVisible,
              palette: palette,
              isBookmarked: context.read<MaktabaReaderCubit>().isBookmarked(
                _currentOffset,
              ),
              onBack: () {
                unawaited(_savePosition());
                MaktabaNavigation.leaveReader(context);
              },
              onDetails: () => unawaited(_openDetails(context, state)),
              onFontSize: () => unawaited(_openFontSize(context, state)),
              onBookmark: () => unawaited(_toggleBookmark()),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPages(
    BuildContext context,
    MaktabaReaderLoaded state,
    MaktabaReaderColors palette,
    MaktabaReaderTypography typography,
    MaktabaReaderDocument document,
    Size pageSize,
  ) {
    if (document.isEmpty) {
      return const AppStateView.empty(
        title: AppStrings.maktabaReaderEmpty,
        variant: AppStateVariant.sheet,
      );
    }
    final sectionTitle = state.activeChapter?.title ?? '';
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverFixedExtentList(
          itemExtent: MaktabaPaperMetrics.pageExtent(pageSize.height),
          delegate: SliverChildBuilderDelegate(
            childCount: document.length,
            (context, index) => Padding(
              padding: const EdgeInsetsDirectional.only(
                start: MaktabaPaperMetrics.sideInset,
                end: MaktabaPaperMetrics.sideInset,
                bottom: MaktabaPaperMetrics.pageGap,
              ),
              child: MaktabaPaperPage(
                palette: palette,
                bookTitle: state.book.title,
                sectionTitle: sectionTitle,
                pageNumber: index + 1,
                totalPages: document.length,
                body: MaktabaReaderPageBody(
                  page: document.pages[index],
                  typography: typography,
                  palette: palette,
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: MaktabaEndOfBook(
            palette: palette,
            onBackToBooks: () {
              unawaited(_savePosition());
              MaktabaNavigation.leaveReader(context);
            },
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(bottom: AppSize.sbp + context.bottomPadding),
          sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
        ),
      ],
    );
  }

  void _toggleToolbar() =>
      setState(() => _isToolbarVisible = !_isToolbarVisible);

  // A chapter switch starts at its saved offset; a font or page change keeps
  // the reader where it is by remembering the character offset.
  void _syncContent(MaktabaReaderLoaded state) {
    final key = Object.hash(
      identityHashCode(state.passages),
      state.restoreOffset,
    );
    if (key == _contentKey) return;
    _contentKey = key;
    _pendingJump = state.restoreOffset;
    _currentOffset = state.restoreOffset;
    _currentPage = 0;
  }

  MaktabaReaderDocument _documentFor(
    MaktabaReaderLoaded state,
    Size pageSize,
    MaktabaReaderTypography typography,
  ) {
    final textScaler = MediaQuery.textScalerOf(context);
    final key = Object.hash(
      identityHashCode(state.passages),
      pageSize.width,
      pageSize.height,
      typography.body.fontSize,
      textScaler.scale(1),
      state.activeChapter?.key,
    );
    return _documentCache.documentFor(key, () {
      final pagination = MaktabaReaderPagination(
        bodySize: MaktabaPaperMetrics.bodySize(pageSize),
        textScaler: textScaler,
        typography: typography,
      );
      return state.book.kind == BookKind.hadith
          ? pagination.paginateHadith(
              state.passages,
              sectionTitle: state.activeChapter?.title,
            )
          : pagination.paginateOpeniti(
              state.passages,
              showSections: state.activeChapter == null,
            );
    });
  }

  void _applyDocument(MaktabaReaderDocument document, Size pageSize) {
    final key = Object.hash(identityHashCode(document), pageSize.height);
    if (key == _appliedDocumentKey) return;
    _appliedDocumentKey = key;
    if (document.isEmpty) return;

    final target = _pendingJump ?? _currentOffset;
    _pendingJump = null;
    _currentOffset = target;
    final index = document.pageIndexForOffset(target);
    _currentPage = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(
        index * MaktabaPaperMetrics.pageExtent(pageSize.height),
      );
    });
  }

  bool _onScroll(
    ScrollNotification notification,
    MaktabaReaderDocument document,
    Size pageSize,
  ) {
    if (document.isEmpty) return false;
    final extent = MaktabaPaperMetrics.pageExtent(pageSize.height);
    if (extent <= 0) return false;
    final index = (notification.metrics.pixels / extent).round().clamp(
      0,
      document.length - 1,
    );
    if (index != _currentPage) {
      setState(() {
        _currentPage = index;
        _currentOffset = document.pages[index].startOffset.toDouble();
      });
    }
    if (notification is ScrollEndNotification) {
      unawaited(_savePosition());
    }
    return false;
  }

  Future<void> _savePosition() async {
    final cubit = context.read<MaktabaReaderCubit>();
    final document = _documentCache.peek();
    if (document == null || document.isEmpty) return;
    await cubit.savePosition(
      _currentOffset,
      progress: (_currentPage + 1) / document.length,
    );
  }

  Future<void> _openDetails(
    BuildContext context,
    MaktabaReaderLoaded state,
  ) async {
    final MaktabaReaderChapter? chapter = await MaktabaSheets.showDetails(
      context,
      state.book.id,
    );
    if (chapter == null || !context.mounted) return;
    await context.read<MaktabaReaderCubit>().selectChapter(chapter);
  }

  Future<void> _openFontSize(
    BuildContext context,
    MaktabaReaderLoaded state,
  ) async {
    final cubit = context.read<MaktabaReaderCubit>();
    await MaktabaSheets.showFontSize(
      context,
      fontSize: state.fontSize,
      onChanged: cubit.previewFontSize,
    );
    if (!context.mounted) return;
    final saved = await cubit.persistFontSize();
    if (!context.mounted || saved) return;
    AppToast.show(
      context,
      AppStrings.maktabaFontSizeSaveError,
      type: AppToastType.error,
    );
  }

  Future<void> _toggleBookmark() async {
    final cubit = context.read<MaktabaReaderCubit>();
    final wasMarked = cubit.isBookmarked(_currentOffset);
    final saved = await cubit.toggleBookmark(
      pageNumber: _currentPage + 1,
      offset: _currentOffset,
    );
    if (!mounted) return;
    AppToast.show(
      context,
      saved
          ? (wasMarked
                ? AppStrings.maktabaBookmarkRemoved
                : AppStrings.maktabaBookmarkAdded)
          : AppStrings.maktabaBookmarkSaveError,
      type: saved ? AppToastType.success : AppToastType.error,
    );
  }
}

// The desk surface with a state on it.
class _MaktabaReaderFrame extends StatelessWidget {
  const _MaktabaReaderFrame({required this.palette, required this.child});

  final MaktabaReaderColors palette;
  final Widget child;

  @override
  Widget build(BuildContext context) => MaktabaReaderDesk(
    palette: palette,
    child: SafeArea(child: child),
  );
}

/// The reader toolbar: back, details, font size and bookmark, and nothing else.
class _MaktabaReaderToolbar extends StatelessWidget {
  const _MaktabaReaderToolbar({
    required this.isVisible,
    required this.palette,
    required this.isBookmarked,
    required this.onBack,
    required this.onDetails,
    required this.onFontSize,
    required this.onBookmark,
  });

  final bool isVisible;
  final MaktabaReaderColors palette;
  final bool isBookmarked;
  final VoidCallback onBack;
  final VoidCallback onDetails;
  final VoidCallback onFontSize;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: context.topPadding + AppSize.p8,
    start: AppSize.p12,
    end: AppSize.p12,
    child: IgnorePointer(
      ignoring: !isVisible,
      child: AnimatedOpacity(
        opacity: isVisible
            ? AppConstants.opacityFull
            : AppConstants.opacityTransparent,
        duration: context.shouldReduceMotion
            ? Duration.zero
            : AppDurations.ms200,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Four tools have to read in full on a 320pt phone, where the
            // button's usual 88pt box does not fit four times.
            final compact =
                constraints.maxWidth < (AppSize.w88 * 4) + (AppSize.p24 * 2);
            final labelFontSize = compact ? 10.0 : null;
            final iconSize = compact ? AppSize.icon12 : null;
            // Each tool takes an equal share of the bar, so four tools fit a
            // 320pt phone without any label being cut.
            Widget tool(Widget button) => Expanded(child: button);
            return AppActionToolbar(
              shouldSpreadHorizontally: true,
              items: [
                tool(
                  AppIconLabelButton(
                    icon: AppIcons.back,
                    label: AppStrings.back,
                    isFilled: false,
                    labelFontSize: labelFontSize,
                    iconSize: iconSize,
                    fitsLabel: true,
                    onPressed: onBack,
                  ),
                ),
                tool(
                  AppIconLabelButton(
                    icon: AppIcons.info,
                    label: AppStrings.maktabaDetails,
                    isFilled: false,
                    labelFontSize: labelFontSize,
                    iconSize: iconSize,
                    fitsLabel: true,
                    onPressed: onDetails,
                  ),
                ),
                tool(
                  AppIconLabelButton(
                    icon: AppIcons.maktabaFontSize,
                    label: AppStrings.fontSize,
                    isFilled: false,
                    labelFontSize: labelFontSize,
                    iconSize: iconSize,
                    fitsLabel: true,
                    onPressed: onFontSize,
                  ),
                ),
                tool(
                  AppIconLabelButton(
                    icon: AppIcons.bookmark,
                    label: isBookmarked
                        ? AppStrings.maktabaBookmarkSaved
                        : AppStrings.maktabaBookmark,
                    isFilled: false,
                    labelFontSize: labelFontSize,
                    iconSize: iconSize,
                    fitsLabel: true,
                    iconColor: isBookmarked ? palette.accent : null,
                    labelColor: isBookmarked ? palette.accent : null,
                    onPressed: onBookmark,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

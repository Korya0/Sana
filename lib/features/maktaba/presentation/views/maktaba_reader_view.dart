import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_info_sheet.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_scroll_restorer.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_passage_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_section_sheet.dart';

class MaktabaReaderView extends StatelessWidget {
  const MaktabaReaderView({required this.bookId, super.key});

  final String bookId;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaReaderCubit>(
    create: (_) {
      final cubit = sl<MaktabaReaderCubit>();
      unawaited(cubit.load(bookId));
      return cubit;
    },
    child: const _MaktabaReaderContent(),
  );
}

class _MaktabaReaderContent extends StatefulWidget {
  const _MaktabaReaderContent();

  @override
  State<_MaktabaReaderContent> createState() => _MaktabaReaderContentState();
}

class _MaktabaReaderContentState extends State<_MaktabaReaderContent>
    with WidgetsBindingObserver {
  bool _searching = false;

  // Reading position: restored once per section, saved when scrolling stops
  final ScrollController _scrollController = ScrollController();
  late final MaktabaScrollRestorer _scrollRestorer = MaktabaScrollRestorer(
    _scrollController,
  );
  MaktabaReaderCubit? _cubit;
  Object? _lastSectionKey;
  bool _handledSection = false;

  // Reader font size from the library settings; null keeps the default
  double? _fontSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadFontSize());
  }

  // Reads the saved font size once; a failure leaves the default in place
  Future<void> _loadFontSize() async {
    final result = await sl<GetMaktabaSettingsUseCase>()();
    if (!mounted) return;
    final settings = switch (result) {
      Success(data: final settings) => settings,
      FailureResult() => null,
    };
    if (settings == null) return;
    setState(() => _fontSize = settings.readerFontSize);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit ??= context.read<MaktabaReaderCubit>();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Keep the position when the app goes to the background; the system may
    // kill it before the page gets a chance to dispose.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _savePosition();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // A restore that never ran would save a stale offset over the stored
    // position, so it is skipped — the stored value is still correct.
    if (!_scrollRestorer.isRestoring) _savePosition();
    _scrollController.dispose();
    super.dispose();
  }

  // Jumps to the stored offset once for each newly shown section
  void _restoreIfNeeded(MaktabaReaderState state) {
    final restoreOffset = switch (state) {
      MaktabaReaderOpenitiLoaded(:final restoreOffset) => restoreOffset,
      MaktabaReaderHadithLoaded(:final restoreOffset) => restoreOffset,
      _ => null,
    };
    if (restoreOffset == null) return;
    final sectionKey = switch (state) {
      MaktabaReaderOpenitiLoaded(:final section) => section,
      MaktabaReaderHadithLoaded(:final sectionNumber) => sectionNumber,
      _ => null,
    };
    if (_handledSection && sectionKey == _lastSectionKey) return;
    _handledSection = true;
    _lastSectionKey = sectionKey;
    _scrollRestorer.restore(restoreOffset);
  }

  // Stores where the user stopped; never while the in-book search is open,
  // because its filtered list would save a meaningless offset.
  void _savePosition() {
    if (_searching || _scrollRestorer.isRestoring) return;
    final cubit = _cubit;
    if (cubit == null || cubit.isClosed) return;
    if (cubit.state is! MaktabaReaderOpenitiLoaded &&
        cubit.state is! MaktabaReaderHadithLoaded) {
      return;
    }
    // The controller is already detached during dispose, so the remembered
    // offset is used instead of falling back to 0.
    final offset = _scrollRestorer.lastOffset;
    if (offset == null) return;
    unawaited(cubit.savePosition(offset));
  }

  // Loaded book of either reader mode
  BookEntity? _bookOf(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final book) => book,
    MaktabaReaderHadithLoaded(:final book) => book,
    _ => null,
  };

  // True when the reader can show a chapter list
  bool _hasSections(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final content) =>
      content.sections.where((section) => section.name.isNotEmpty).length >= 2,
    MaktabaReaderHadithLoaded(:final sections) => sections.length >= 2,
    _ => false,
  };

  // App bar title, named as soon as the book is resolved
  String _title(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final book) => book.title,
    MaktabaReaderHadithLoaded(:final book) => book.title,
    MaktabaReaderLoading(:final title) => title ?? AppStrings.maktabaFullTitle,
    _ => AppStrings.maktabaFullTitle,
  };

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) {
      context.read<MaktabaReaderCubit>().clearSearch();
    }
  }

  Future<void> _openInfo(BuildContext context, BookEntity book) =>
      AppBottomSheet.show<void>(
        context: context,
        child: MaktabaBookInfoSheet(book: book),
      );

  Future<void> _openSections(
    BuildContext context,
    MaktabaReaderState state,
  ) async {
    final cubit = context.read<MaktabaReaderCubit>();
    switch (state) {
      case MaktabaReaderOpenitiLoaded(
        :final content,
        :final section,
      ):
        final entries = <MaktabaSectionEntry>[
          const MaktabaSectionEntry(
            title: AppStrings.maktabaSectionAll,
          ),
          for (final chapter in content.sections)
            if (chapter.name.isNotEmpty)
              MaktabaSectionEntry(title: chapter.name, name: chapter.name),
        ];
        final selected = await AppBottomSheet.show<MaktabaSectionEntry>(
          context: context,
          child: MaktabaSectionSheet(
            entries: entries,
            selectedName: section,
          ),
        );
        if (selected == null || !context.mounted) return;
        cubit.selectSection(selected.name);
      case MaktabaReaderHadithLoaded(
        :final sections,
        :final sectionNumber,
      ):
        final entries = <MaktabaSectionEntry>[
          for (final item in sections)
            MaktabaSectionEntry(
              title: item.title.isEmpty ? '${item.number}' : item.title,
              number: item.number,
              isLatin: true,
            ),
        ];
        final selected = await AppBottomSheet.show<MaktabaSectionEntry>(
          context: context,
          child: MaktabaSectionSheet(
            entries: entries,
            selectedNumber: sectionNumber,
            description: AppStrings.maktabaSectionsSheetSubtitle,
          ),
        );
        final number = selected?.number;
        if (number == null || !context.mounted) return;
        await cubit.selectHadithSection(number);
      default:
        return;
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<MaktabaReaderCubit, MaktabaReaderState>(
    builder: (context, state) {
      final book = _bookOf(state);
      final isOpeniti = state is MaktabaReaderOpenitiLoaded;
      _restoreIfNeeded(state);

      return PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _savePosition();
        },
        child: Scaffold(
          body: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              _scrollRestorer.remember(notification.metrics.pixels);
              if (notification is ScrollEndNotification) _savePosition();
              return false;
            },
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Header
                CommonSliverAppBar(
                  title: _title(state),
                  showBack: true,
                  onBackPressed: () => context.pop(),
                  actions: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isOpeniti)
                          AppIconButton(
                            icon: _searching ? AppIcons.close : AppIcons.search,
                            tooltip: _searching
                                ? AppStrings.maktabaCloseSearch
                                : AppStrings.maktabaReaderSearch,
                            onPressed: _toggleSearch,
                          ),
                        if (_hasSections(state))
                          AppIconButton(
                            icon: AppIcons.maktabaSection,
                            tooltip: AppStrings.maktabaSectionsSheetTitle,
                            onPressed: () => unawaited(
                              _openSections(context, state),
                            ),
                          ),
                        if (book != null)
                          AppIconButton(
                            icon: AppIcons.info,
                            tooltip: AppStrings.maktabaInfo,
                            onPressed: () =>
                                unawaited(_openInfo(context, book)),
                          ),
                      ],
                    ),
                  ],
                ),

                // In-book search
                if (_searching && isOpeniti)
                  SliverPadding(
                    padding: EdgeInsets.only(
                      left: AppSize.p16,
                      right: AppSize.p16,
                      top: AppSize.p8,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: AppTextField(
                        autofocus: true,
                        hint: AppStrings.maktabaReaderSearchHint,
                        leading: Icon(
                          AppIcons.search,
                          size: AppSize.icon20,
                          color: context.color.iconSecondary,
                        ),
                        trailing: AppIconButton(
                          icon: AppIcons.close,
                          tooltip: AppStrings.maktabaCloseSearch,
                          onPressed: _toggleSearch,
                        ),
                        onChanged: context.read<MaktabaReaderCubit>().search,
                      ),
                    ),
                  ),

                // Body
                SliverLayoutBuilder(
                  builder: (context, sliverConstraints) {
                    final fillHeight = sliverConstraints.remainingPaintExtent;
                    return switch (state) {
                      MaktabaReaderOpenitiLoaded(
                        :final section,
                        :final passages,
                      ) =>
                        SliverMainAxisGroup(
                          slivers: [
                            if (section != null)
                              SliverPadding(
                                padding: EdgeInsets.only(
                                  left: AppSize.p16,
                                  right: AppSize.p16,
                                  top: AppSize.p8,
                                ),
                                sliver: SliverToBoxAdapter(
                                  child: _CurrentSectionCard(
                                    title: section,
                                    onShowAll: () => context
                                        .read<MaktabaReaderCubit>()
                                        .selectSection(null),
                                  ),
                                ),
                              ),
                            if (passages.isEmpty)
                              const SliverToBoxAdapter(
                                child: AppStateView(
                                  icon: AppIcons.empty,
                                  title: AppStrings.maktabaReaderEmpty,
                                  isEmbedded: true,
                                ),
                              )
                            else
                              AppSliverList(
                                padding: EdgeInsets.only(
                                  left: AppSize.p16,
                                  right: AppSize.p16,
                                  top: AppSize.p8,
                                ),
                                itemCount: passages.length,
                                separatorBuilder: (_, _) =>
                                    AppGap.h(AppSize.p8),
                                itemBuilder: (context, index) =>
                                    MaktabaPassageCard(
                                      passage: passages[index],
                                      showSection: section == null,
                                      fontSize: _fontSize,
                                    ),
                              ),
                            SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
                          ],
                        ),
                      MaktabaReaderHadithLoaded(
                        :final sections,
                        :final sectionNumber,
                        :final passages,
                      ) =>
                        SliverMainAxisGroup(
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.only(
                                left: AppSize.p16,
                                right: AppSize.p16,
                                top: AppSize.p8,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: _CurrentSectionCard(
                                  title: _hadithSectionTitle(
                                    sections,
                                    sectionNumber,
                                  ),
                                  badge: '$sectionNumber',
                                ),
                              ),
                            ),
                            if (passages.isEmpty)
                              const SliverToBoxAdapter(
                                child: AppStateView(
                                  icon: AppIcons.empty,
                                  title: AppStrings.maktabaNoContent,
                                  isEmbedded: true,
                                ),
                              )
                            else
                              AppSliverList(
                                padding: EdgeInsets.only(
                                  left: AppSize.p16,
                                  right: AppSize.p16,
                                  top: AppSize.p8,
                                ),
                                itemCount: passages.length,
                                separatorBuilder: (_, _) =>
                                    AppGap.h(AppSize.p8),
                                itemBuilder: (context, index) =>
                                    MaktabaPassageCard(
                                      passage: passages[index],
                                      isHadith: true,
                                      showSection: false,
                                      fontSize: _fontSize,
                                    ),
                              ),
                            SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
                          ],
                        ),
                      MaktabaReaderError(:final message) => SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppErrorView(
                          message: message,
                          onRetry: () => unawaited(
                            context.read<MaktabaReaderCubit>().retry(),
                          ),
                          fillHeight: fillHeight,
                        ),
                      ),
                      // A saved book often resolves before the route animation
                      // ends, so the initial frame stays blank and the loading
                      // view only appears for a genuinely slow read.
                      MaktabaReaderInitial() => const SliverFillRemaining(
                        hasScrollBody: false,
                        child: SizedBox.shrink(),
                      ),
                      MaktabaReaderLoading() => const MaktabaReaderSkeleton(),
                    };
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  String _hadithSectionTitle(
    List<HadithSectionEntity> sections,
    int number,
  ) {
    for (final section in sections) {
      if (section.number == number) {
        return section.title.isEmpty ? '$number' : section.title;
      }
    }
    return '$number';
  }
}

class _CurrentSectionCard extends StatelessWidget {
  const _CurrentSectionCard({
    required this.title,
    this.badge,
    this.onShowAll,
  });

  final String title;
  final String? badge;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p12,
      vertical: AppSize.p8,
    ),
    child: Row(
      children: [
        // Section mark
        Icon(
          AppIcons.maktabaSection,
          size: AppSize.icon20,
          color: context.color.iconBrand,
        ),
        AppGap.w(AppSize.p8),

        // Title
        Expanded(
          child: Text(
            title,
            textDirection: badge == null ? null : TextDirection.ltr,
            textAlign: badge == null ? null : TextAlign.left,
            maxLines: AppConstants.maxTwoLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font14W700Primary(context),
          ),
        ),

        // Badge or reset
        if (badge != null) ...[
          AppGap.w(AppSize.p8),
          Text(
            badge!,
            maxLines: AppConstants.maxOneLine,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ] else if (onShowAll != null) ...[
          AppGap.w(AppSize.p8),
          AppTextButton(
            label: AppStrings.maktabaSectionAll,
            onPressed: onShowAll,
          ),
        ],
      ],
    ),
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_info_sheet.dart';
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
  static const double _pageGap = MaktabaPaperMetrics.pageGap;

  bool _searching = false;
  MaktabaReaderCubit? _cubit;

  // Reader settings load once; failures keep the defaults.
  MaktabaSettingsEntity? _settings;

  // Position is stored as an absolute character offset so it survives a font
  // size or page size change. It maps back to a page through the paginator.
  double _currentOffset = 0;
  double? _pendingJumpOffset;
  double _preSearchOffset = 0;

  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();

  MaktabaReaderDocument? _appliedDocument;
  Size? _appliedPageSize;
  MaktabaReaderMode? _appliedMode;
  Object? _documentKey;
  MaktabaReaderDocument? _document;

  Object? _sectionKey;
  String? _lastQuery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadSettings());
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
    _savePosition();
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final result = await sl<GetMaktabaSettingsUseCase>()();
    if (!mounted) return;
    if (result case Success(data: final settings)) {
      setState(() => _settings = settings);
    }
  }

  Future<void> _toggleMode(MaktabaSettingsEntity settings) async {
    final next = settings.copyWith(readerMode: settings.readerMode.toggled);
    setState(() => _settings = next);
    await sl<UpdateMaktabaSettingsUseCase>()(next);
  }

  // Reads the saved position once per section / search, without rebuilding.
  void _syncState(MaktabaReaderState state) {
    final newSection = switch (state) {
      MaktabaReaderOpenitiLoaded(:final section) => section,
      MaktabaReaderHadithLoaded(:final sectionNumber) => sectionNumber,
      _ => null,
    };
    final newQuery = state is MaktabaReaderOpenitiLoaded ? state.query : null;
    final restoreOffset = switch (state) {
      MaktabaReaderOpenitiLoaded(:final restoreOffset) => restoreOffset,
      MaktabaReaderHadithLoaded(:final restoreOffset) => restoreOffset,
      _ => 0.0,
    };

    final first = _sectionKey == null && _lastQuery == null;
    final sectionChanged = newSection != _sectionKey;
    final queryChanged = newQuery != _lastQuery;
    if (!first && !sectionChanged && !queryChanged) return;

    final previousQuery = _lastQuery;
    _sectionKey = newSection;
    _lastQuery = newQuery;

    if (first || sectionChanged) {
      _setPendingJump(restoreOffset);
      return;
    }

    // Search filters the passages, so its results start from the top. Leaving
    // the search returns to where the reader was before opening it.
    final startedSearch =
        newQuery != null && newQuery.isNotEmpty &&
        (previousQuery == null || previousQuery.isEmpty);
    final endedSearch =
        (newQuery == null || newQuery.isEmpty) &&
        previousQuery != null &&
        previousQuery.isNotEmpty;

    if (startedSearch) {
      _preSearchOffset = _currentOffset;
      _setPendingJump(0);
    } else if (endedSearch) {
      _setPendingJump(_preSearchOffset);
    } else {
      _setPendingJump(0);
    }
  }

  void _setPendingJump(double offset) {
    _currentOffset = offset;
    _pendingJumpOffset = offset;
  }

  void _savePosition() {
    if (_searching) return;
    final cubit = _cubit;
    if (cubit == null || cubit.isClosed) return;
    if (cubit.state is! MaktabaReaderOpenitiLoaded &&
        cubit.state is! MaktabaReaderHadithLoaded) {
      return;
    }
    unawaited(cubit.savePosition(_currentOffset));
  }

  BookEntity? _bookOf(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final book) => book,
    MaktabaReaderHadithLoaded(:final book) => book,
    _ => null,
  };

  bool _hasSections(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final content) =>
      content.sections.where((section) => section.name.isNotEmpty).length >= 2,
    MaktabaReaderHadithLoaded(:final sections) => sections.length >= 2,
    _ => false,
  };

  String _title(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final book) => book.title,
    MaktabaReaderHadithLoaded(:final book) => book.title,
    MaktabaReaderLoading(:final title) => title ?? AppStrings.maktabaFullTitle,
    _ => AppStrings.maktabaFullTitle,
  };

  String _runningSection(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final section) =>
      section ?? AppStrings.maktabaSectionAll,
    MaktabaReaderHadithLoaded(:final sections, :final sectionNumber) =>
      _hadithSectionTitle(sections, sectionNumber),
    _ => '',
  };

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
          const MaktabaSectionEntry(title: AppStrings.maktabaSectionAll),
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

  MaktabaReaderDocument _documentFor(
    MaktabaReaderState state,
    Size pageSize,
    MaktabaReaderTypography typography,
  ) {
    final passages = switch (state) {
      MaktabaReaderOpenitiLoaded(:final passages) => passages,
      MaktabaReaderHadithLoaded(:final passages) => passages,
      _ => null,
    };
    if (passages == null || passages.isEmpty) {
      return const MaktabaReaderDocument([]);
    }

    final textScaler = MediaQuery.textScalerOf(context);
    final key = Object.hash(
      identityHashCode(state),
      identityHashCode(passages),
      pageSize.width,
      pageSize.height,
      typography.body.fontSize,
      textScaler.scale(1),
      switch (state) {
        MaktabaReaderOpenitiLoaded(:final section) => section,
        MaktabaReaderHadithLoaded(:final sectionNumber) => sectionNumber,
        _ => null,
      },
      state is MaktabaReaderOpenitiLoaded ? state.query : null,
    );
    if (key == _documentKey && _document != null) return _document!;

    final pagination = MaktabaReaderPagination(
      bodySize: MaktabaPaperMetrics.bodySize(pageSize),
      textScaler: textScaler,
      typography: typography,
    );
    final document = switch (state) {
      MaktabaReaderOpenitiLoaded(:final passages, :final section, :final query) =>
        pagination.paginateOpeniti(
          passages,
          showSections: section == null && query.isEmpty,
        ),
      MaktabaReaderHadithLoaded(
        :final passages,
        :final sections,
        :final sectionNumber,
      ) =>
        pagination.paginateHadith(
          passages,
          sectionTitle: _hadithSectionTitle(sections, sectionNumber),
        ),
      _ => const MaktabaReaderDocument([]),
    };

    _documentKey = key;
    _document = document;
    return document;
  }

  // Moves to the stored page once the new document and its controller exist.
  void _applyDocument(
    MaktabaReaderDocument document,
    Size pageSize,
    MaktabaReaderMode mode,
  ) {
    final documentChanged =
        !identical(document, _appliedDocument) || pageSize != _appliedPageSize;
    final modeChanged = mode != _appliedMode;
    if (!documentChanged && !modeChanged) return;

    _appliedDocument = document;
    _appliedPageSize = pageSize;
    _appliedMode = mode;
    if (document.isEmpty) return;

    final target = _pendingJumpOffset ?? _currentOffset;
    _pendingJumpOffset = null;
    _currentOffset = target;
    final index = document.pageIndexForOffset(target);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mode == MaktabaReaderMode.paged) {
        if (_pageController.hasClients) _pageController.jumpToPage(index);
      } else if (_scrollController.hasClients) {
        _scrollController.jumpTo(index * (pageSize.height + _pageGap));
      }
    });
  }

  void _onPageChanged(int index, MaktabaReaderDocument document) {
    if (index < 0 || index >= document.length) return;
    _currentOffset = document.pages[index].startOffset.toDouble();
    _savePosition();
  }

  void _onScroll(
    ScrollNotification notification,
    MaktabaReaderDocument document,
    Size pageSize,
  ) {
    if (document.isEmpty) return;
    final extent = pageSize.height + _pageGap;
    if (extent <= 0) return;
    final index = (notification.metrics.pixels / extent)
        .round()
        .clamp(0, document.length - 1);
    _currentOffset = document.pages[index].startOffset.toDouble();
    if (notification is ScrollEndNotification) _savePosition();
  }

  Size _paperSize(Size available, MaktabaReaderMode mode) =>
      MaktabaPaperMetrics.paperSize(available, mode);

  @override
  Widget build(BuildContext context) {
    final palette = MaktabaReaderPalette.of(context);
    return BlocBuilder<MaktabaReaderCubit, MaktabaReaderState>(
      builder: (context, state) {
        final settings = _settings ?? const MaktabaSettingsEntity();
        final typography = MaktabaReaderTypography.of(
          context,
          settings.readerFontSize,
          palette,
        );
        _syncState(state);
        final mode = settings.readerMode;

        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) _savePosition();
          },
          child: Scaffold(
            backgroundColor: palette.deskTop,
            body: MaktabaReaderDesk(
              palette: palette,
              child: SafeArea(
                child: Column(
                  children: [
                    MaktabaReaderTopBar(
                      title: _title(state),
                      palette: palette,
                      onBack: () {
                        _savePosition();
                        context.pop();
                      },
                      actions: _actions(context, state, settings, palette),
                    ),
                    if (_searching && state is MaktabaReaderOpenitiLoaded)
                      Padding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          bottom: AppSize.p8,
                        ),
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
                          onChanged:
                              context.read<MaktabaReaderCubit>().search,
                        ),
                      ),
                    Expanded(
                      child: _body(
                        context,
                        state,
                        palette,
                        typography,
                        mode,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _actions(
    BuildContext context,
    MaktabaReaderState state,
    MaktabaSettingsEntity settings,
    MaktabaReaderPalette palette,
  ) {
    final book = _bookOf(state);
    final isOpeniti = state is MaktabaReaderOpenitiLoaded;
    final nextMode = settings.readerMode.toggled;
    return [
      if (state is MaktabaReaderOpenitiLoaded ||
          state is MaktabaReaderHadithLoaded)
        AppIconButton(
          icon: nextMode == MaktabaReaderMode.continuous
              ? AppIcons.list
              : AppIcons.maktabaTafsir,
          tooltip: nextMode == MaktabaReaderMode.continuous
              ? AppStrings.maktabaReaderModeContinuous
              : AppStrings.maktabaReaderModePaged,
          color: palette.ink,
          onPressed: () => unawaited(_toggleMode(settings)),
        ),
      if (isOpeniti)
        AppIconButton(
          icon: _searching ? AppIcons.close : AppIcons.search,
          tooltip: _searching
              ? AppStrings.maktabaCloseSearch
              : AppStrings.maktabaReaderSearch,
          color: palette.ink,
          onPressed: _toggleSearch,
        ),
      if (_hasSections(state))
        AppIconButton(
          icon: AppIcons.maktabaSection,
          tooltip: AppStrings.maktabaSectionsSheetTitle,
          color: palette.ink,
          onPressed: () => unawaited(_openSections(context, state)),
        ),
      if (book != null)
        AppIconButton(
          icon: AppIcons.info,
          tooltip: AppStrings.maktabaInfo,
          color: palette.ink,
          onPressed: () => unawaited(_openInfo(context, book)),
        ),
    ];
  }

  Widget _body(
    BuildContext context,
    MaktabaReaderState state,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography,
    MaktabaReaderMode mode,
  ) {
    switch (state) {
      case MaktabaReaderError(:final message):
        return Center(
          child: SingleChildScrollView(
            child: AppErrorView(
              message: message,
              onRetry: () => unawaited(
                context.read<MaktabaReaderCubit>().retry(),
              ),
              isEmbedded: true,
            ),
          ),
        );
      case MaktabaReaderInitial():
        return const SizedBox.shrink();
      case MaktabaReaderLoading():
        return LayoutBuilder(
          builder: (context, constraints) {
            final pageSize = _paperSize(
              Size(constraints.maxWidth, constraints.maxHeight),
              mode,
            );
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSize.p16),
              child: SizedBox(
                height: pageSize.height,
                child: MaktabaReaderPageSkeleton(
                  palette: palette,
                  bookTitle: _title(state),
                  sectionTitle: '',
                ),
              ),
            );
          },
        );
      case MaktabaReaderOpenitiLoaded(:final passages):
      case MaktabaReaderHadithLoaded(:final passages):
        if (passages.isEmpty) {
          return Center(
            child: AppStateView(
              icon: AppIcons.empty,
              title: state is MaktabaReaderOpenitiLoaded
                  ? AppStrings.maktabaReaderEmpty
                  : AppStrings.maktabaNoContent,
              isEmbedded: true,
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final available = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            if (available.width <= 0 || available.height <= 0) {
              return const SizedBox.shrink();
            }
            final pageSize = _paperSize(available, mode);
            final document = _documentFor(state, pageSize, typography);
            _applyDocument(document, pageSize, mode);
            if (document.isEmpty) return const SizedBox.shrink();

            return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                _onScroll(notification, document, pageSize);
                return false;
              },
              child: mode == MaktabaReaderMode.paged
                  ? _pagedBody(
                      state,
                      document,
                      pageSize,
                      palette,
                      typography,
                    )
                  : _continuousBody(
                      state,
                      document,
                      pageSize,
                      palette,
                      typography,
                    ),
            );
          },
        );
    }
  }

  Widget _pagedBody(
    MaktabaReaderState state,
    MaktabaReaderDocument document,
    Size pageSize,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography,
  ) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: 14,
      end: 22,
      bottom: _pageGap,
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        // The next page waiting under the current one.
        Positioned(
          left: -7,
          top: 7,
          bottom: 7,
          right: 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.paperBack,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: palette.paperEdge),
            ),
          ),
        ),
        Positioned.fill(
          child: PageView.builder(
            controller: _pageController,
            clipBehavior: Clip.none,
            itemCount: document.length,
            onPageChanged: (index) => _onPageChanged(index, document),
            itemBuilder: (context, index) => _page(
              state,
              document,
              index,
              pageSize,
              palette,
              typography,
              foldedCorner: true,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _continuousBody(
    MaktabaReaderState state,
    MaktabaReaderDocument document,
    Size pageSize,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography,
  ) => ListView.builder(
    controller: _scrollController,
    padding: EdgeInsets.zero,
    itemExtent: pageSize.height + _pageGap,
    itemCount: document.length,
    itemBuilder: (context, index) => Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        bottom: _pageGap,
      ),
      child: SizedBox(
        height: pageSize.height,
        child: _page(
          state,
          document,
          index,
          pageSize,
          palette,
          typography,
        ),
      ),
    ),
  );

  Widget _page(
    MaktabaReaderState state,
    MaktabaReaderDocument document,
    int index,
    Size pageSize,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography, {
    bool foldedCorner = false,
  }) => MaktabaPaperPage(
    palette: palette,
    bookTitle: _title(state),
    sectionTitle: _runningSection(state),
    pageNumber: index + 1,
    totalPages: document.length,
    foldedCorner: foldedCorner,
    body: MaktabaReaderPageBody(
      page: document.pages[index],
      typography: typography,
      palette: palette,
    ),
  );
}

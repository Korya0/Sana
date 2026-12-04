import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';

class MaktabaTafsirView extends StatelessWidget {
  const MaktabaTafsirView({required this.slug, required this.surah, super.key});

  final String slug;
  final int surah;

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaTafsirCubit>(
    create: (_) {
      final cubit = sl<MaktabaTafsirCubit>();
      unawaited(cubit.load(slug, surah));
      return cubit;
    },
    child: _MaktabaTafsirContent(slug: slug, surah: surah),
  );
}

class _MaktabaTafsirContent extends StatefulWidget {
  const _MaktabaTafsirContent({required this.slug, required this.surah});

  final String slug;
  final int surah;

  @override
  State<_MaktabaTafsirContent> createState() => _MaktabaTafsirContentState();
}

class _MaktabaTafsirContentState extends State<_MaktabaTafsirContent>
    with WidgetsBindingObserver {
  static const double _pageGap = MaktabaPaperMetrics.pageGap;

  MaktabaTafsirCubit? _cubit;

  // Reader settings load once; failures keep the defaults.
  MaktabaSettingsEntity? _settings;

  // Position is stored as an absolute character offset so it survives a font
  // size or page size change. It maps back to a page through the paginator.
  double _currentOffset = 0;
  double? _pendingJumpOffset;
  bool _restored = false;

  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();

  MaktabaReaderDocument? _appliedDocument;
  Size? _appliedPageSize;
  MaktabaReaderMode? _appliedMode;
  Object? _documentKey;
  MaktabaReaderDocument? _document;

  String get _surahName =>
      widget.surah >= 1 && widget.surah <= maktabaSurahNames.length
      ? maktabaSurahNames[widget.surah - 1]
      : '';

  String get _title => _surahName.isEmpty
      ? maktabaTafsirTitle(widget.slug)
      : AppStrings.maktabaSurahTitle(_surahName);

  String get _sourceTitle => maktabaTafsirTitle(widget.slug);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadSettings());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit ??= context.read<MaktabaTafsirCubit>();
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

  // Reads the saved position once, after the surah finishes loading.
  void _syncState(MaktabaTafsirState state) {
    if (_restored || state is! MaktabaTafsirLoaded) return;
    _restored = true;
    _currentOffset = state.restoreOffset;
    _pendingJumpOffset = state.restoreOffset;
  }

  void _savePosition() {
    final cubit = _cubit;
    if (cubit == null || cubit.isClosed) return;
    if (cubit.state is! MaktabaTafsirLoaded) return;
    unawaited(cubit.savePosition(_currentOffset));
  }

  MaktabaReaderDocument _documentFor(
    MaktabaTafsirState state,
    Size pageSize,
    MaktabaReaderTypography typography,
  ) {
    if (state is! MaktabaTafsirLoaded || state.ayahs.isEmpty) {
      return const MaktabaReaderDocument([]);
    }
    final ayahs = state.ayahs;
    final textScaler = MediaQuery.textScalerOf(context);
    final key = Object.hash(
      identityHashCode(state),
      identityHashCode(ayahs),
      pageSize.width,
      pageSize.height,
      typography.body.fontSize,
      textScaler.scale(1),
      widget.slug,
    );
    if (key == _documentKey && _document != null) return _document!;

    final pagination = MaktabaReaderPagination(
      bodySize: MaktabaPaperMetrics.bodySize(pageSize),
      textScaler: textScaler,
      typography: typography,
    );
    final document = pagination.paginateTafsir(
      ayahs,
      surahTitle: _sourceTitle,
    );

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

  @override
  Widget build(BuildContext context) {
    final palette = MaktabaReaderPalette.of(context);
    return BlocBuilder<MaktabaTafsirCubit, MaktabaTafsirState>(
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
                      title: _title,
                      palette: palette,
                      onBack: () {
                        _savePosition();
                        context.pop();
                      },
                      actions: _actions(settings, palette),
                    ),
                    Expanded(
                      child: _body(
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
    MaktabaSettingsEntity settings,
    MaktabaReaderPalette palette,
  ) {
    final nextMode = settings.readerMode.toggled;
    return [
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
    ];
  }

  Widget _body(
    MaktabaTafsirState state,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography,
    MaktabaReaderMode mode,
  ) {
    switch (state) {
      case MaktabaTafsirError(:final message):
        return Center(
          child: SingleChildScrollView(
            child: AppErrorView(
              message: message,
              onRetry: () => unawaited(
                context.read<MaktabaTafsirCubit>().retry(),
              ),
              isEmbedded: true,
            ),
          ),
        );
      case MaktabaTafsirInitial():
        return const SizedBox.shrink();
      case MaktabaTafsirLoading():
        return LayoutBuilder(
          builder: (context, constraints) {
            final pageSize = MaktabaPaperMetrics.paperSize(
              Size(constraints.maxWidth, constraints.maxHeight),
              mode,
            );
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSize.p16),
              child: SizedBox(
                height: pageSize.height,
                child: MaktabaReaderPageSkeleton(
                  palette: palette,
                  bookTitle: _title,
                  sectionTitle: _sourceTitle,
                ),
              ),
            );
          },
        );
      case MaktabaTafsirLoaded(:final ayahs):
        if (ayahs.isEmpty) {
          return const Center(
            child: AppStateView(
              icon: AppIcons.empty,
              title: AppStrings.maktabaNoContent,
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
            final pageSize = MaktabaPaperMetrics.paperSize(available, mode);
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
                      document,
                      pageSize,
                      palette,
                      typography,
                    )
                  : _continuousBody(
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
    MaktabaReaderDocument document,
    int index,
    Size pageSize,
    MaktabaReaderPalette palette,
    MaktabaReaderTypography typography, {
    bool foldedCorner = false,
  }) => MaktabaPaperPage(
    palette: palette,
    bookTitle: _title,
    sectionTitle: _sourceTitle,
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

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_library/quran_library.dart' hide QuranState;
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';

class QuranView extends StatelessWidget {
  const QuranView({super.key, this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  Widget build(BuildContext context) => BlocProvider<QuranCubit>(
    create: (_) {
      final cubit = sl<QuranCubit>();
      unawaited(cubit.initialize());
      return cubit;
    },
    child: _QuranViewContent(initialShortcut: initialShortcut),
  );
}

class _QuranViewContent extends StatelessWidget {
  const _QuranViewContent({required this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  Widget build(BuildContext context) => BlocBuilder<QuranCubit, QuranState>(
    builder: (context, state) => switch (state) {
      QuranInitial() || QuranLoading() => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverSafeArea(
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    color: context.color.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      QuranReady() => _QuranLibraryReader(
        initialShortcut: initialShortcut,
      ),
      QuranFailed(:final message) => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverSafeArea(
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: AppErrorView(
                  message: message,
                  onRetry: () => context.read<QuranCubit>().retry(),
                ),
              ),
            ),
          ],
        ),
      ),
    },
  );
}

class _QuranLibraryReader extends StatefulWidget {
  const _QuranLibraryReader({required this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  State<_QuranLibraryReader> createState() => _QuranLibraryReaderState();
}

class _QuranLibraryReaderState extends State<_QuranLibraryReader> {
  final GlobalKey _libraryKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.initialShortcut != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openShortcut());
    }
  }

  @override
  Widget build(BuildContext context) => QuranLibraryScreen(
    key: _libraryKey,
    parentContext: context,
    isDark: context.isDark,
    appLanguageCode: AppConstants.arLocaleCode,
    // Show the Mushaf only — hide the Quran/Ten-Recitations switch,
    // the side display-mode (Quran/Tafsir) switch and the audio bar.
    isShowTabBar: false,
    isShowDisplayModeBar: false,
    isShowAudioSlider: false,
    topBarStyle:
        QuranTopBarStyle.defaults(
          isDark: context.isDark,
          context: context,
        ).copyWith(
          showAudioButton: false,
          showBackButton: true,
          backIconPath: AppAssets.quranBackArrow,
        ),
    ayahMenuStyle: AyahMenuStyle.defaults(
      isDark: context.isDark,
      context: context,
    ).copyWith(showPlayAllButton: false),
  );

  void _openShortcut({int attempt = 0}) {
    if (!mounted) return;

    final menuButton = _findMenuButton();
    if (menuButton == null || menuButton.onPressed == null) {
      if (attempt < 3) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _openShortcut(attempt: attempt + 1),
        );
      } else {
        _showShortcutError();
      }
      return;
    }

    // The package keeps its menu callback private. In its RTL toolbar, the
    // menu button is the second rightmost IconButton after the back button.
    menuButton.onPressed!.call();
    final shortcut = widget.initialShortcut!;
    if (shortcut.tabIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _selectShortcutTab(shortcut),
      );
    }
  }

  IconButton? _findMenuButton() {
    final context = _libraryKey.currentContext;
    if (context == null) return null;

    final toolbarBottom = MediaQuery.paddingOf(context).top + 80;
    final buttons = <({IconButton button, double x})>[];

    void visit(Element element) {
      final widget = element.widget;
      if (widget is IconButton && widget.onPressed != null) {
        final renderObject = element.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          final position = renderObject.localToGlobal(Offset.zero);
          if (position.dy >= 0 && position.dy <= toolbarBottom) {
            buttons.add((button: widget, x: position.dx));
          }
        }
      }
      element.visitChildElements(visit);
    }

    context.visitChildElements(visit);
    buttons.sort((a, b) => b.x.compareTo(a.x));
    return buttons.length > 1 ? buttons[1].button : null;
  }

  void _selectShortcutTab(
    QuranLibraryShortcut shortcut, {
    int attempt = 0,
  }) {
    if (!mounted) return;

    final controller = _findMenuTabController();
    if (controller == null) {
      if (attempt < 4) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _selectShortcutTab(shortcut, attempt: attempt + 1),
        );
      } else {
        _showShortcutError();
      }
      return;
    }

    controller.animateTo(shortcut.tabIndex);
  }

  TabController? _findMenuTabController() {
    final context = _libraryKey.currentContext;
    if (context == null) return null;

    final overlay = Navigator.of(context).overlay;
    if (overlay == null) return null;

    TabController? controller;

    void visit(Element element) {
      if (controller != null) return;

      final widget = element.widget;
      if (widget is TabBar && widget.tabs.length == 3) {
        final candidate = DefaultTabController.maybeOf(element);
        if (candidate?.length == 3) {
          controller = candidate;
          return;
        }
      }
      element.visitChildElements(visit);
    }

    overlay.context.visitChildElements(visit);
    return controller;
  }

  void _showShortcutError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.quranShortcutError)),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart' hide QuranState;
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/core/widgets/views/app_screen_bottom_inset.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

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
      QuranInitial() || QuranLoading() => const _QuranLoadingState(),
      QuranReady() => _QuranLibraryReader(
        initialShortcut: initialShortcut,
      ),
      QuranFailed(:final message) => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: AppStateView.error(
                  message: message,
                  variant: AppStateVariant.inline,
                  onRetry: () => context.read<QuranCubit>().retry(),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppScreenBottomInset(),
      ),
    },
  );
}

class _QuranLoadingState extends StatelessWidget {
  const _QuranLoadingState();

  // No app-owned loading UI: the library provides its own indicator once the
  // reader renders (developer decision D-001 in the feature README).
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SizedBox.shrink(),
    bottomNavigationBar: AppScreenBottomInset(),
  );
}

class _QuranLibraryReader extends StatefulWidget {
  const _QuranLibraryReader({required this.initialShortcut});

  final QuranLibraryShortcut? initialShortcut;

  @override
  State<_QuranLibraryReader> createState() => _QuranLibraryReaderState();
}

class _QuranLibraryReaderState extends State<_QuranLibraryReader> {
  /// The full library top bar shows index, search and bookmarks. Shortcut
  /// indexes are resolved against this count instead of being hard-coded.
  static const int _menuTabCount = 3;

  final QuranMenuController _menuController = QuranMenuController();
  bool _isTogglingTasmee = false;

  @override
  void initState() {
    super.initState();
    AudioCtrl.instance.state.isAyahAudioControlsRequested.value = false;
    if (widget.initialShortcut != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openShortcut());
    }
  }

  @override
  void dispose() {
    // The library controllers are global; stop the work they own so their
    // ticker, microphone session and audio do not outlive the reader route.
    if (AutoScrollCtrl.instance.state.isActive.value) {
      AutoScrollCtrl.instance.stopAutoScroll();
    }
    if (TasmeeCtrl.instance.state.isTasmeeMode.value) {
      TasmeeCtrl.instance.exitTasmeeMode();
    }
    _stopAudio();
    _menuController.dispose();
    super.dispose();
  }

  /// Stops Quran playback and ends any ayah audio session.
  ///
  /// The audio controller is permanent, so it is only touched when it already
  /// exists: leaving the reader must never boot the audio service to stop it.
  void _stopAudio() {
    if (!Get.isRegistered<AudioCtrl>()) return;
    final audioCtrl = Get.find<AudioCtrl>();
    final audioState = audioCtrl.state;
    if (!audioState.isPlaying.value &&
        !audioState.isAyahAudioControlsRequested.value &&
        !audioState.isPlayingSurahsMode) {
      return;
    }
    audioState.isPlayingSurahsMode = false;
    unawaited(audioState.stopAllAudio());
  }

  @override
  Widget build(BuildContext context) => QuranLibraryScreen(
    parentContext: context,
    menuController: _menuController,
    isDark: context.isDark,
    appLanguageCode: AppConstants.arLocaleCode,
    indexTabStyle:
        IndexTabStyle.defaults(
          isDark: context.isDark,
          context: context,
        ).copyWith(
          surahNumberDecorationColor: context.color.primary,
          surahNumberTextColor: context.color.textOnPrimary,
        ),
    // Library controls hidden
    isShowTabBar: false,
    isShowDisplayModeBar: false,
    isShowAudioSlider: true,
    isShowAudioSliderOnlyAfterAyahPlayback: true,
    downloadFontsDialogStyle: _downloadFontsDialogStyle(context),
    bannerStyle:
        BannerStyle.downloadFonts(
          isDark: false,
          context: context,
        ).copyWith(
          bannerSvgWidth: 150,
          bannerSvgHeight: 40,
          //   svgBannerColor: context.isDark ? context.color.primary : null,
        ),

    topBottomQuranStyle:
        TopBottomQuranStyle.defaults(
          isDark: context.isDark,
          context: context,
        ).copyWith(
          surahNameColor: context.color.textPrimary,
          juzTextColor: context.color.textPrimary,
          hizbTextColor: context.color.textPrimary,
          pageNumberColor: context.color.textPrimary,
          sajdaNameColor: context.color.textPrimary,
        ),
    topBarStyle:
        QuranTopBarStyle.defaults(
          isDark: context.isDark,
          context: context,
        ).copyWith(
          showAudioButton: false,
          showBackButton: true,
          showMenuButton: false,
          showTasmeeButton: false,
          showAutoScrollButton: false,
          showFontsButton: false,
          showTajweedButton: false,
          backIconPath: AppAssets.quranBackArrow,
          backButtonLabel: AppStrings.back,
          backButtonIconSize: AppSize.icon16,
          backButtonLabelFontSize: AppSize.f11,
          backButtonLabelColor: context.color.textPrimary,
          backButtonVerticalOffset: -AppSize.p4,
          iconColor: context.color.iconPrimary,
          iconSize: AppSize.icon24,
          height: AppSize.h64,
          customTopBarWidgets: [
            const AppActionToolbarDivider(direction: Axis.horizontal),
            _QuranTopBarAction(
              iconWidget: QuranLibraryIcon(
                type: QuranLibraryIconType.menu,
                size: AppSize.icon16,
                color: context.color.iconPrimary,
              ),
              label: AppStrings.quranIndex,
              width: AppSize.w52,
              labelFontSize: AppSize.f11,
              onPressed: () => _menuController.openMenu(),
            ),
            const AppActionToolbarDivider(direction: Axis.horizontal),
            _QuranTopBarAction(
              iconWidget: QuranLibraryIcon(
                type: QuranLibraryIconType.fonts,
                size: AppSize.icon16,
                color: context.color.iconPrimary,
              ),
              label: AppStrings.quranFonts,
              width: AppSize.w52,
              labelFontSize: AppSize.f11,
              onPressed: () => _showFontsDialog(context),
            ),
            const Spacer(),
            Obx(() {
              final isActive = TasmeeCtrl.instance.state.isTasmeeMode.value;
              return _QuranTopBarAction(
                icon: AppIcons.microphone,
                label: isActive
                    ? AppStrings.quranTasmeeEnabled
                    : AppStrings.quranTasmeeDisabled,
                width: AppSize.w88,
                iconSize: AppSize.icon16,
                labelFontSize: AppSize.f11,
                iconColor: isActive
                    ? context.color.iconPrimary
                    : context.color.iconDisabled,
                labelColor: isActive ? null : context.color.textDisabled,
                onPressed: () => unawaited(_toggleTasmee()),
              );
            }),
            const AppActionToolbarDivider(direction: Axis.horizontal),
            Obx(() {
              final isActive = AutoScrollCtrl.instance.state.isActive.value;
              return _QuranTopBarAction(
                iconWidget: QuranLibraryIcon(
                  type: QuranLibraryIconType.autoScroll,
                  size: AppSize.icon16,
                  color: isActive
                      ? context.color.iconPrimary
                      : context.color.iconDisabled,
                ),
                label: isActive
                    ? AppStrings.quranAutoScrollEnabled
                    : AppStrings.quranAutoScrollDisabled,
                width: AppSize.w88,
                labelFontSize: AppSize.f11,
                labelColor: isActive ? null : context.color.textDisabled,
                onPressed: _toggleAutoScroll,
              );
            }),
          ],
        ),
    ayahMenuStyle:
        AyahMenuStyle.defaults(
          isDark: context.isDark,
          context: context,
        ).copyWith(
          showPlayAllButton: false,
          iconSize: AppSize.icon20,
          playButtonLabel: AppStrings.quranAudio,
          tafsirButtonLabel: AppStrings.quranTafsir,
          copyButtonLabel: AppStrings.quranCopy,
          bookmarksGroupLabel: AppStrings.quranBookmarks,
          actionLabelFontSize: AppSize.f10,
          actionLabelColor: context.color.textPrimary,
        ),
  );

  Future<void> _toggleTasmee() async {
    if (_isTogglingTasmee) return;
    final tasmeeController = TasmeeCtrl.instance;
    if (tasmeeController.state.isTasmeeMode.value) {
      tasmeeController.toggleTasmeeMode();
      return;
    }

    _isTogglingTasmee = true;
    try {
      final result = await sl<MicrophonePermissionService>().checkPermission();
      if (!mounted) return;

      switch (result) {
        case Success(data: MicrophonePermissionStatus.granted):
          tasmeeController.toggleTasmeeMode();
        case Success(data: final status):
          await AppBottomSheet.show<void>(
            context: context,
            child: _MicrophonePermissionSheet(
              initialStatus: status,
              onGranted: _activateTasmee,
            ),
          );
        case FailureResult(:final failure):
          _showPermissionError(failure.message);
      }
    } finally {
      _isTogglingTasmee = false;
    }
  }

  void _activateTasmee() {
    if (!mounted) return;
    TasmeeCtrl.instance.toggleTasmeeMode();
  }

  void _toggleAutoScroll() {
    final controller = AutoScrollCtrl.instance;
    if (controller.state.isActive.value) {
      controller.stopAutoScroll();
    } else {
      controller.startAutoScroll(
        QuranCtrl.instance.state.currentPageNumber.value,
      );
    }
  }

  void _showFontsDialog(BuildContext context) {
    AppDialog.show<void>(
      context: context,
      elevation: AppSize.p4,
      builder: (dialogContext) {
        final style = _downloadFontsDialogStyle(dialogContext);
        return FontsDownloadWidget(
          downloadFontsDialogStyle: style,
          languageCode: AppConstants.arLocaleCode,
          isDark: dialogContext.isDark,
          isFontsLocal: false,
          ctrl: QuranCtrl.instance,
        );
      },
    );
  }

  DownloadFontsDialogStyle _downloadFontsDialogStyle(BuildContext context) {
    final color = context.color;
    return DownloadFontsDialogStyle.defaults(context.isDark, context).copyWith(
      backgroundColor: color.secondaryScaffoldBackgroundColor,
      dividerColor: color.dividerColor,
      downloadButtonBackgroundColor: color.actionPrimary,
      downloadingStyle: AppTextStyles.font14W500Primary(context),
      fontNameStyle: AppTextStyles.font16W500Primary(context),
      iconColor: color.iconBrand,
      linearProgressBackgroundColor: color.trackColor,
      linearProgressColor: color.primary,
      notesColor: color.textSecondary,
      notesStyle: AppTextStyles.font14W500Secondary(context),
      titleColor: color.textPrimary,
      titleStyle: AppTextStyles.font16W700Primary(context),
      closeIconColor: color.iconNeutral,
      backgroundGradient: LinearGradient(
        colors: [
          color.secondaryScaffoldBackgroundColor,
          color.secondaryScaffoldBackgroundColor,
        ],
      ),
    );
  }

  void _showPermissionError(String message) {
    if (!mounted) return;
    AppToast.show(context, message, type: AppToastType.error);
  }

  void _openShortcut() {
    if (!mounted) return;
    final shortcut = widget.initialShortcut;
    if (shortcut == null) return;
    final tabIndex = shortcut.tabIndexFor(_menuTabCount);
    if (tabIndex == null) return;
    _menuController.openMenu(initialTabIndex: tabIndex);
  }
}

class _QuranTopBarAction extends StatelessWidget {
  const _QuranTopBarAction({
    this.icon,
    this.iconWidget,
    required this.label,
    required this.onPressed,
    this.width,
    this.iconSize,
    this.iconColor,
    this.labelColor,
    this.labelFontSize,
  }) : assert((icon == null) != (iconWidget == null));

  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback onPressed;
  final double? width;
  final double? iconSize;
  final Color? iconColor;
  final Color? labelColor;
  final double? labelFontSize;

  @override
  Widget build(BuildContext context) {
    final desiredWidth = width ?? AppSize.w52;
    final resolvedWidth = math.max(
      desiredWidth,
      math.max(AppSize.h48, AppConstants.minTapTarget),
    );
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: resolvedWidth),
      child: AppIconLabelButton(
        icon: icon,
        iconWidget: iconWidget,
        label: label,
        iconColor: iconColor ?? context.color.iconPrimary,
        labelColor: labelColor,
        labelFontSize: labelFontSize,
        iconSize: iconSize,
        minWidth: resolvedWidth,
        isFilled: false,
        onPressed: onPressed,
      ),
    );
  }
}

class _MicrophonePermissionSheet extends StatefulWidget {
  const _MicrophonePermissionSheet({
    required this.initialStatus,
    required this.onGranted,
  });

  final MicrophonePermissionStatus initialStatus;
  final VoidCallback onGranted;

  @override
  State<_MicrophonePermissionSheet> createState() =>
      _MicrophonePermissionSheetState();
}

class _MicrophonePermissionSheetState extends State<_MicrophonePermissionSheet>
    with WidgetsBindingObserver {
  late bool _showDeniedState =
      widget.initialStatus == MicrophonePermissionStatus.permanentlyDenied;
  bool _isRequesting = false;
  bool _waitingForSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForSettings) {
      unawaited(_recheckPermission());
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSize.p16,
          end: AppSize.p16,
          top: AppSize.p8,
        ),
        child: AppSheetHeader(
          title: AppStrings.quranTasmee,
          onDismiss: _closeSheet,
        ),
      ),
      const AppDivider(),
      Flexible(
        fit: FlexFit.loose,
        child: SingleChildScrollView(
          child: _showDeniedState
              ? AppStateView.microphoneDenied(
                  onOpenSettings: () => unawaited(_openSettings()),
                )
              : AppStateView.microphonePermission(
                  onAllow: () => unawaited(_requestPermission()),
                ),
        ),
      ),
    ],
  );

  Future<void> _requestPermission() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);
    final result = await sl<MicrophonePermissionService>().requestPermission();
    if (!mounted) return;

    switch (result) {
      case Success(data: MicrophonePermissionStatus.granted):
        _closeSheet();
        widget.onGranted();
      case Success():
        setState(() => _showDeniedState = true);
      case FailureResult(:final failure):
        _showError(failure.message);
    }

    if (mounted) setState(() => _isRequesting = false);
  }

  /// Closes this sheet's own route.
  ///
  /// The sheet is pushed on the root navigator, so popping that navigator
  /// blindly would pop the reader if the sheet had already been dismissed.
  void _closeSheet() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent || !route.canPop) return;
    Navigator.of(context).pop();
  }

  Future<void> _openSettings() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);
    _waitingForSettings = true;
    final result = await sl<MicrophonePermissionService>().openAppSettings();
    if (!mounted) return;

    switch (result) {
      case Success():
        break;
      case FailureResult(:final failure):
        _waitingForSettings = false;
        _showError(failure.message);
    }

    if (mounted) setState(() => _isRequesting = false);
  }

  Future<void> _recheckPermission() async {
    _waitingForSettings = false;
    final result = await sl<MicrophonePermissionService>().checkPermission();
    if (!mounted) return;

    switch (result) {
      case Success(data: MicrophonePermissionStatus.granted):
        _closeSheet();
        widget.onGranted();
      case Success():
        setState(() => _showDeniedState = true);
      case FailureResult(:final failure):
        _showError(failure.message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    AppToast.show(context, message, type: AppToastType.error);
  }
}

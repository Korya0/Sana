import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_library/quran_library.dart' hide QuranState;
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/core/widgets/views/app_permission_state.dart';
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
  final QuranMenuController _menuController = QuranMenuController();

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
    _menuController.dispose();
    super.dispose();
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
    // Hide the Quran/Ten-Recitations switch and the side display-mode
    // (Quran/Tafsir) switch. The audio bar appears when ayah playback starts.
    isShowTabBar: false,
    isShowDisplayModeBar: false,
    isShowAudioSlider: true,
    isShowAudioSliderOnlyAfterAyahPlayback: true,
    downloadFontsDialogStyle: DownloadFontsDialogStyle.defaults(
      context.isDark,
      context,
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
              labelFontSize: AppSize.f11 * .9,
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
              labelFontSize: AppSize.f11 * .9,
              onPressed: () => _showFontsDialog(context),
            ),
            const Spacer(),
            StreamBuilder<bool>(
              stream: TasmeeCtrl.instance.state.isTasmeeMode.stream,
              initialData: TasmeeCtrl.instance.state.isTasmeeMode.value,
              builder: (context, snapshot) {
                final isActive = snapshot.data ?? false;
                return _QuranTopBarAction(
                  icon: AppIcons.microphone,
                  label: isActive
                      ? AppStrings.quranTasmeeEnabled
                      : AppStrings.quranTasmeeDisabled,
                  width: AppSize.w88,
                  iconSize: AppSize.icon20,
                  labelFontSize: AppSize.f11 * .9,
                  iconColor: isActive
                      ? context.color.iconPrimary
                      : context.color.iconDisabled,
                  labelColor: isActive ? null : context.color.textDisabled,
                  onPressed: () => unawaited(_toggleTasmee()),
                );
              },
            ),
            const AppActionToolbarDivider(direction: Axis.horizontal),
            StreamBuilder<bool>(
              stream: AutoScrollCtrl.instance.state.isActive.stream,
              initialData: AutoScrollCtrl.instance.state.isActive.value,
              builder: (context, snapshot) {
                final isActive = snapshot.data ?? false;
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
                  labelFontSize: AppSize.f11 * .9,
                  labelColor: isActive ? null : context.color.textDisabled,
                  onPressed: _toggleAutoScroll,
                );
              },
            ),
          ],
        ),
    ayahMenuStyle:
        AyahMenuStyle.defaults(
          isDark: context.isDark,
          context: context,
        ).copyWith(
          showPlayAllButton: false,
          playButtonLabel: AppStrings.quranAudio,
          tafsirButtonLabel: AppStrings.quranTafsir,
          copyButtonLabel: AppStrings.quranCopy,
          bookmarksGroupLabel: AppStrings.quranBookmarks,
          actionLabelFontSize: 9,
          actionLabelColor: context.color.textPrimary,
        ),
  );

  Future<void> _toggleTasmee() async {
    final tasmeeController = TasmeeCtrl.instance;
    if (tasmeeController.state.isTasmeeMode.value) {
      tasmeeController.toggleTasmeeMode();
      return;
    }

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
  }

  void _activateTasmee() {
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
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
    final style = DownloadFontsDialogStyle.defaults(
      context.isDark,
      context,
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSize.r8),
        ),
        elevation: AppSize.p4,
        backgroundColor: style.backgroundColor,
        child: FontsDownloadWidget(
          downloadFontsDialogStyle: style,
          languageCode: AppConstants.arLocaleCode,
          isDark: context.isDark,
          isFontsLocal: false,
          ctrl: QuranCtrl.instance,
        ),
      ),
    );
  }

  void _showPermissionError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openShortcut() {
    if (!mounted) return;
    final shortcut = widget.initialShortcut;
    if (shortcut == null) return;
    _menuController.openMenu(initialTabIndex: shortcut.tabIndex);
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
  Widget build(BuildContext context) => SizedBox(
    width: width ?? AppSize.w52,
    child: AppIconLabelButton(
      icon: icon,
      iconWidget: iconWidget,
      label: label,
      iconColor: iconColor ?? context.color.iconPrimary,
      labelColor: labelColor,
      labelFontSize: labelFontSize,
      iconSize: iconSize,
      minWidth: 0,
      isFilled: false,
      onPressed: onPressed,
    ),
  );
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
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(AppSize.p16),
    child: _showDeniedState
        ? AppPermissionState.microphoneDenied(
            onOpenSettings: () => unawaited(_openSettings()),
          )
        : AppPermissionState.microphonePermission(
            onAllow: () => unawaited(_requestPermission()),
          ),
  );

  Future<void> _requestPermission() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);
    final result = await sl<MicrophonePermissionService>().requestPermission();
    if (!mounted) return;

    switch (result) {
      case Success(data: MicrophonePermissionStatus.granted):
        widget.onGranted();
      case Success():
        setState(() => _showDeniedState = true);
      case FailureResult(:final failure):
        _showError(failure.message);
    }

    if (mounted) setState(() => _isRequesting = false);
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
        widget.onGranted();
      case Success():
        setState(() => _showDeniedState = true);
      case FailureResult(:final failure):
        _showError(failure.message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';

enum AppSizeClass { compact, medium, expanded, large }

extension ContextExtension on BuildContext {
  // AppTheme always registers the AppColors extension.
  AppColors get color => Theme.of(this).extension<AppColors>()!;
  // AppTheme always registers the MaktabaReaderColors extension.
  MaktabaReaderColors get readerColors =>
      Theme.of(this).extension<MaktabaReaderColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // System UI
  Widget systemUiOverlay(Widget child) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      systemNavigationBarColor: AppColorsCommon.transparent,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    ),
    child: child,
  );

  // Focus
  void unfocus() => FocusScope.of(this).unfocus();

  // Navigation

  /// Pops only if this route is still top-most (guards against double taps).
  void popOnce<T>([T? result]) {
    final route = ModalRoute.of(this);
    if (route != null && route.isCurrent && Navigator.of(this).canPop()) {
      Navigator.of(this).pop(result);
    }
  }

  // Motion
  bool get shouldReduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  // Text Scaling
  Widget preventTextScaling(Widget child) => MediaQuery(
    data: MediaQuery.of(this).copyWith(textScaler: const TextScaler.linear(1)),
    child: child,
  );

  AppSizeClass get sizeClass {
    final width = MediaQuery.sizeOf(this).width;
    if (width < AppSize.bpMobile) return AppSizeClass.compact;
    if (width < AppSize.bpTablet) return AppSizeClass.medium;
    if (width < AppSize.bpDesktop) return AppSizeClass.expanded;
    return AppSizeClass.large;
  }

  // Keyboard
  double get keyboardHeight => MediaQuery.viewInsetsOf(this).bottom;

  // Padding
  double get topPadding => MediaQuery.paddingOf(this).top;
  double get bottomPadding => MediaQuery.paddingOf(this).bottom;

  // App bar
  double get appBarInset => kToolbarHeight + topPadding;

  // Viewport ceilings for overlays and their scrollable bodies
  double get maxSheetHeight =>
      (MediaQuery.sizeOf(this).height - appBarInset - keyboardHeight)
          .clamp(0.0, double.infinity)
          .toDouble();

  double get maxSheetBodyHeight {
    final sheetChromeHeight = AppSize.h150;
    return (maxSheetHeight - sheetChromeHeight)
        .clamp(0.0, double.infinity)
        .toDouble();
  }

  // Text block
  // Grows with the text scaler so scaled lines still fit; the caller's
  // ConstrainedBox lets the surface exceed the floor instead of clipping text.
  double textBlockMinHeight(
    TextStyle style, {
    int lines = AppConstants.maxTwoLines,
  }) {
    final scaled = MediaQuery.textScalerOf(this).scale(style.fontSize ?? 0);
    final lineHeight =
        scaled * (style.height ?? AppConstants.lineHeightCompact);
    final verticalPadding = AppSize.p16;
    final borderChrome = AppSize.borderWidth * AppConstants.boxBorderSides;
    return (lineHeight * lines) + verticalPadding + borderChrome;
  }
}

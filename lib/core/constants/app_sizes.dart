import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';

class AppSize {
  AppSize._();

  static late double _shortestSide;

  static void init(BuildContext context) {
    _shortestSide = MediaQuery.sizeOf(context).shortestSide;
  }

  // Keyboard
  static double keyboardHeight(BuildContext context) =>
      MediaQuery.viewInsetsOf(context).bottom;

  // App bar
  static double appBarInset(BuildContext context) =>
      kToolbarHeight + MediaQuery.paddingOf(context).top;

  // Viewport ceilings for overlays and their scrollable bodies
  static double maxSheetHeight(BuildContext context) =>
      (MediaQuery.sizeOf(context).height -
              appBarInset(context) -
              keyboardHeight(context))
          .clamp(0.0, double.infinity)
          .toDouble();

  static double maxSheetBodyHeight(BuildContext context) =>
      (maxSheetHeight(context) - h150)
          .clamp(0.0, double.infinity)
          .toDouble();

  // Text block
  // Grows with the text scaler so scaled lines still fit; the caller's
  // ConstrainedBox lets the surface exceed the floor instead of clipping text.
  static double textBlockMinHeight(
    BuildContext context,
    TextStyle style, {
    int lines = AppConstants.maxTwoLines,
  }) {
    final scaled = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 0);
    final lineHeight = scaled * (style.height ?? AppConstants.lineHeightCompact);
    return (lineHeight * lines) + p16 + (borderWidth * AppConstants.boxBorderSides);
  }

  // Breakpoints
  static const double bpMobile = 600;
  static const double bpTablet = 900;
  static const double bpDesktop = 1200;

  // Scaling

  /// Scales [value] relative to screen width and clamps to 0.8-1.3 band.
  static double _scaled(double value) {
    final scaled = value * (_shortestSide / 375);
    final min = value < 0 ? value * 1.3 : value * 0.8;
    final max = value < 0 ? value * 0.8 : value * 1.3;
    return scaled.clamp(min, max);
  }

  // Icons
  static double get icon16 => _scaled(16);
  static double get icon20 => _scaled(20);
  static double get icon24 => _scaled(24);
  static double get icon32 => _scaled(32);
  static double get icon40 => _scaled(40);
  static double get icon48 => _scaled(48);

  // Padding
  static double get p2 => _scaled(2);
  static double get p4 => _scaled(4);
  static double get p6 => _scaled(6);
  static double get p8 => _scaled(8);
  static double get p12 => _scaled(12);
  static double get p16 => _scaled(16);
  static double get p20 => _scaled(20);
  static double get p24 => _scaled(24);
  static double get p32 => _scaled(32);
  static double get p40 => _scaled(40);
  static double get p48 => _scaled(48);

  // Screen padding
  static EdgeInsets get shp => EdgeInsets.symmetric(horizontal: p16);
  static double get stp => p16;
  static double get sbp => p12;

  // Fonts
  static double get f10 => _scaled(10);
  static double get f11 => _scaled(11);
  static double get f12 => _scaled(12);
  static double get f13 => _scaled(13);
  static double get f14 => _scaled(14);
  static double get f16 => _scaled(16);
  static double get f20 => _scaled(20);
  static double get f24 => _scaled(24);
  static double get f32 => _scaled(32);
  static double get f48 => _scaled(48);

  // Heights
  static double get h18 => _scaled(18);
  static double get h30 => _scaled(30);
  static double get h40 => _scaled(40);
  static double get h44 => _scaled(44);
  static double get h48 => _scaled(48);
  static double get h52 => _scaled(52);
  static double get h56 => _scaled(56);
  static double get h64 => _scaled(64);
  static double get h72 => _scaled(72);
  static double get h75 => _scaled(75);
  static double get h88 => _scaled(88);
  static double get h100 => _scaled(100);
  static double get h120 => _scaled(120);
  static double get h135 => _scaled(135);
  static double get h150 => _scaled(150);
  static double get h200 => _scaled(200);

  // Widths
  static double get w4 => _scaled(4);
  static double get w8 => _scaled(8);
  static double get w24 => _scaled(24);
  static double get w40 => _scaled(40);
  static double get w48 => _scaled(48);
  static double get w52 => _scaled(52);
  static double get w72 => _scaled(72);
  static double get w88 => _scaled(88);
  static double get w140 => _scaled(140);

  // Radii
  static double get r4 => _scaled(4);
  static double get r8 => _scaled(8);
  static double get r12 => _scaled(12);
  static double get r16 => _scaled(16);
  static double get r18 => _scaled(18);
  static double get r24 => _scaled(24);
  static double get r26 => _scaled(26);

  static double get circularRadius => _scaled(99);

  // Borders
  static double get borderWidth => _scaled(1);
  static double get dividerThickness => _scaled(1);
  static double get progressStrokeWidth => _scaled(4);
  static double get progressStrokeWidthLarge => _scaled(8);

  // Reorder
  static double get reorderScrollThreshold => _scaled(80);

  // Layout
  static const double contentMaxWidth = 640;
  static const double categoryTileMaxExtentMobile = 100;
  static const double categoryTileMaxExtentTablet = 150;

  /// Tablet gets a larger grid tile; phone keeps the original size.
  static double get categoryTileMaxExtent => _shortestSide >= bpMobile
      ? categoryTileMaxExtentTablet
      : categoryTileMaxExtentMobile;

  /// Explicit cell height so card content never overflows.
  static double get azkarCategoryTileHeight => h88;

  // Qibla
  static double get compassDiameter => _scaled(260);
  static double get compassRadius => compassDiameter / 2;
  static double get qiblaKaabaIconSize => _scaled(34);
  static double get qiblaCenterDotSize => _scaled(7);
  static double get qiblaPointerWidth => _scaled(4);
  static double get qiblaPointerHeight => _scaled(18);
  static double get qiblaHelpIllustrationHeight => _scaled(210);
  static double get qiblaHelpIllustrationSize => _scaled(170);
  static double get qiblaHelpTextHeight => _scaled(64);
  static double get qiblaHelpDotSize => _scaled(8);
  static double get qiblaHelpDotActiveWidth => _scaled(22);
}

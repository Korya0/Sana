class AppConstants {
  AppConstants._();

  // Locale
  static const String arLocaleCode = 'ar';

  // Theme
  static const String themeLight = 'light';
  static const String themeDark = 'dark';
  static const String themeSystem = 'system';

  // UI limits
  static const int maxOneLine = 1;
  static const int maxTwoLines = 2;
  static const int zikrTextMaxLength = 500;
  static const int zikrVirtueMaxLength = 250;
  static const int targetCountMaxDigits = 4;

  // Touch
  // Unscaled on purpose: this is the accessibility floor, not a design size.
  static const double minTapTarget = 48;

  // Azkar
  static const int azkarCategorySkeletonCount = 24;
  static const int azkarCategoriesColumnCount = 3;
  static const double azkarCategoryLabelLineHeight = 1.3;
  static const double azkarSkeletonBarWidthPrimary = 0.72;
  static const double azkarSkeletonBarWidthSecondary = 0.5;
  static const double fadeThroughHalfInterval = 0.5;
  static const int azkarListSkeletonCount = 2;
  static const int skeletonZikrRepetitions = 3;
  static const double compactNumberScaleThreshold = 1.3;
  static const Duration customAzkarSkeletonDelay150ms = Duration(
    milliseconds: 150,
  );
  static const int fontSizeSliderDivisions = 6;

  // Tasbeeh
  static const int tasbeehMaxCount = 9999;
  static const int tasbeehTextMaxLength = 500;
  static const int tasbeehBeadCount = 27;
  static const int tasbeehDotCount = 33;
  static const double tasbeehDotGapFactor = 1.55;
  static const int tasbeehFreeModeCeiling = 999;
  static const int tasbeehFreeModeReset = 1000;
  static const double tasbeehMaxDotSize = 9;
  static const double tasbeehMinDotSize = 2;
  static const Duration tasbeehEnterCard260ms = Duration(milliseconds: 260);
  static const Duration tasbeehCountUp600ms = Duration(milliseconds: 600);
  static const Duration tasbeehSwitchState280ms = Duration(milliseconds: 280);
  static const Duration tasbeehFillDot220ms = Duration(milliseconds: 220);
  static const Duration tasbeehComplete420ms = Duration(milliseconds: 420);
  static const Duration tasbeehChipStagger40ms = Duration(milliseconds: 40);
  static const Duration tasbeehReduceMotion120ms = Duration(milliseconds: 120);
  static const double tasbeehEnterRise = 8;
  static const double tasbeehChipRise = 6;
  static const double tasbeehStateSlide = 12;
  static const double tasbeehDotPopStart = 0.35;
  static const double tasbeehDotPopPeak = 1.25;
  static const double tasbeehRingPulse = 1.04;
  static const double tasbeehNumberPulse = 1.08;
  static const double tasbeehPulseGlow = 0.10;
  static const double tasbeehChipIntervalSpan = 0.62;

  // Bead arc
  static const double beadArcWidthInset = 5;
  static const double beadArcCenterYRatio = 0.95;
  static const double beadArcRadiusXRatio = 0.42;
  static const double beadArcRadiusYRatio = 0.78;
  static const double beadArcBeadRadiusRatio = 0.9;

  // Text line heights
  static const double lineHeightCompact = 1;
  static const double lineHeightQuran = 1.6;
  static const double lineHeightZikr = 1.8;
  static const double lineHeightDialog = 1.5;

  // Animations
  static const Duration hapticGap200ms = Duration(milliseconds: 200);
  static const Duration animationFast200ms = Duration(milliseconds: 200);
  static const Duration animationNormal300ms = Duration(milliseconds: 300);
  static const Duration animationSlow400ms = Duration(milliseconds: 400);
  static const Duration animationSlower500ms = Duration(milliseconds: 500);
  static const Duration tasbeehGaugeFill1400ms = Duration(milliseconds: 1400);
  static const Duration tasbeehCountUp1500ms = Duration(milliseconds: 1500);
  static const Duration toastDuration2s = Duration(seconds: 2);
  static const Duration pressFadeIn70ms = Duration(milliseconds: 70);
  static const Duration pressFadeOut150ms = Duration(milliseconds: 150);
  static const Duration pressMinVisible100ms = Duration(milliseconds: 100);
  static const Duration tapCooldown120ms = Duration(milliseconds: 120);

  // Reorder auto scroll
  static const double reorderSpeedPxPerSecond = 1200;
  static const Duration reorderTickFallback16ms = Duration(milliseconds: 16);
  static const Duration reorderTickMax50ms = Duration(milliseconds: 50);
  static const double reorderScrollEpsilon = 0.5;

  // Geometry counts
  static const int boxBorderSides = 2;

  // Marquee text
  static const double marqueeSpeedPxPerSecond = 28;
  static const Duration marqueePause2s = Duration(seconds: 2);
  static const double marqueeBlankRatio = 0.1;

  // Opacity & scale
  static const double opacityTransparent = 0;
  static const double opacityGhost = 0.12;
  static const double opacitySubtle = 0.2;
  static const double opacitySoft = 0.3;
  static const double opacityFaint = 0.4;
  static const double opacityMuted = 0.5;
  static const double opacityFull = 1;
  static const double opacityPressed = 0.55;
  static const double opacityDisabled = 0.45;
  static const double scaleCompleted = 0.98;
  static const double scaleNormal = 1;

  // Ratios
  static const double progressStart = 0;
  static const double progressComplete = 1;
  static const double sheetMaxHeightRatio = 0.4;

  // Azkar behaviour
  static const int counterCompactLimit = 99;
  static const double azkarScrollSearchFraction = 0.45;
  static const double azkarCardFocusAlignment = 0.12;
  static const int azkarScrollMaxSteps = 24;

  // Elevation
  static const double elevationNone = 0;

  // Input limits
  static const int nameMaxLength = 100;
  static const int minTextLength = 3;

  // Qibla
  static const int qiblaFacingTolerance = 6;
  static const double qiblaTiltTolerance = 25.0;
  static const int qiblaCompassTicks = 72;
  static const double qiblaKaabaLatitude = 21.4225;
  static const double qiblaKaabaLongitude = 39.8262;
  static const double earthRadiusKm = 6371.0;
  static const Duration qiblaCompassProbeTimeout600ms = Duration(
    milliseconds: 600,
  );
  static const Duration qiblaLocationTimeout12s = Duration(seconds: 12);
  static const int qiblaLocationDistanceFilter10m = 10;
  static const double qiblaMagStrengthMin15uT = 15.0;
  static const double qiblaMagStrengthMax95uT = 95.0;
  static const double qiblaHeadingSmoothing025 = 0.25;
  static const Duration compassRotation150ms = Duration(milliseconds: 150);
  static const Duration qiblaCrossFade180ms = Duration(milliseconds: 180);
  static const Duration qiblaTextThrottle300ms = Duration(milliseconds: 300);
  static const Duration qiblaBarFill400ms = Duration(milliseconds: 400);
  static const Duration qiblaDialogClose150ms = Duration(milliseconds: 150);
  static const Duration qiblaHelpRotate1600ms = Duration(milliseconds: 1600);
  static const Duration qiblaHelpSwing800ms = Duration(milliseconds: 800);
  static const double qiblaCheckmarkStartScale = 0.8;
  static const double qiblaDialogStartScale = 0.92;
  static const double qiblaHelpPhoneStartScale = 1.08;
  static const int qiblaHelpPageCount = 3;
  static const int qiblaHelpRotateCycles = 2;
}

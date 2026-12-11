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
  static const int targetCountMaxDigits = 4;

  // Touch
  // Unscaled on purpose: this is the accessibility floor, not a design size.
  static const double minTapTarget = 48;

  // Azkar category label line height (read by core theme text styles)
  static const double azkarCategoryLabelLineHeight = 1.3;

  // Text line heights
  static const double lineHeightCompact = 1;
  static const double lineHeightQuran = 1.6;
  static const double lineHeightZikr = 1.8;
  static const double lineHeightDialog = 1.5;

  // Reorder auto scroll
  static const double reorderSpeedPxPerSecond = 1200;
  static const double reorderScrollEpsilon = 0.5;

  // Geometry counts
  static const int boxBorderSides = 2;

  // Marquee text
  static const double marqueeSpeedPxPerSecond = 28;
  static const double marqueeBlankRatio = 0.1;

  // Opacity & scale
  static const double opacityTransparent = 0;
  static const double opacityGhost = 0.12;
  static const double opacitySubtle = 0.2;
  static const double opacityFaint = 0.4;
  static const double opacityMuted = 0.5;
  static const double opacityFull = 1;
  static const double opacityPressed = 0.55;
  static const double opacityDisabled = 0.45;
  static const double scaleCompleted = 0.98;
  static const double scaleNormal = 1;
  static const double scaleSwitch = 0.85;

  // Motion ratios
  static const double fadeThroughHalfInterval = 0.5;
  static const double stateIconStartScale = 0.85;
  static const double popupStartScale = 0.96;
  static const double toastSlideDistance = 0.08;

  // Ratios
  static const double progressStart = 0;
  static const double progressComplete = 1;

  // Elevation
  static const double elevationNone = 0;

  // Input limits
  static const int nameMaxLength = 100;
  static const int minTextLength = 3;

  // Location
  static const int locationDistanceFilter10m = 10;

  // Qibla checkmark scale (also read by the quran feature)
  static const double qiblaCheckmarkStartScale = 0.8;

  // Qibla facing/tilt tuning (read by domain entities, so it lives in core)
  static const int qiblaFacingTolerance = 6;
  static const double qiblaTiltTolerance = 25.0;
}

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

  // Reset badge digit shown on the counter reset control
  static const String resetBadgeLabel = '0';

  // Touch
  // Unscaled on purpose: this is the accessibility floor, not a design size.
  static const double minTapTarget = 48;

  // Text line heights
  static const double lineHeightCompact = 1;
  static const double lineHeightQuran = 1.6;
  static const double lineHeightZikr = 1.8;
  static const double lineHeightDialog = 1.5;
  static const double lineHeightLabel = 1.3;

  // Reorder auto scroll
  static const double reorderSpeedPxPerSecond = 1200;
  static const double reorderScrollEpsilon = 0.5;

  // Geometry counts
  static const int boxBorderSides = 2;

  // Counter ceiling for rings without a target (effectively unbounded)
  static const int counterCeiling = 1 << 30;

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
  static const double revealSlideFraction = 0.06;

  // Ratios
  static const double progressStart = 0;
  static const double progressComplete = 1;

  // Elevation
  static const double elevationNone = 0;

  // Input limits
  static const int nameMaxLength = 100;
  static const int minTextLength = 3;

  // Help illustration checkmark scale (shared by the qibla and quran
  // help flows, so it is cross-feature rather than qibla tuning)
  static const double helpCheckmarkStartScale = 0.8;
}

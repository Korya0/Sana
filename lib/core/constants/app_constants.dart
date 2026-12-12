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

  // Maktaba
  // Cover width/height ratio of the drawn book cover.
  static const double maktabaCoverAspectRatio = 0.72;
  // Started books listed inside the home card.
  static const int maktabaHomeCardBooksLimit = 6;
  // Stored recent book ids, capped so the list never grows unbounded.
  static const int maktabaRecentBooksStoredLimit = 20;
  // Rows the home card shows before the list scrolls; the last one is cut off
  // by the card edge so the scroll is visible.
  static const double maktabaHomeCardVisibleRows = 3.4;
  // Scroll cache ahead of the reader viewport so heavy pages build early.
  static const double maktabaScrollCacheExtent = 1200;
  // Loading skeletons mirror the real layouts without measuring the device.
  static const int maktabaSkeletonBookCount = 4;
  static const int maktabaSkeletonCategoryCount = 5;
  static const int maktabaSkeletonLineCount = 3;
  // Reader font slider steps between the min and max size.
  static const int maktabaFontSizeDivisions = 6;
  // Reader progress is stored as a 0-1 fraction of the document.
  static const int maktabaProgressPercentScale = 100;
}

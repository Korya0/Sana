class AppAssets {
  AppAssets._();

  // Svgs
  static const String logoLight = 'assets/svgs/logo_light.svg';
  static const String logoDark = 'assets/svgs/logo_dark.svg';
  static const String quranBackArrow = 'assets/svgs/quran_back_arrow.svg';

  // Azkar
  static const String azkarCategories = 'assets/json/azkar/categories.json';

  /// The category key is also the asset file name: `morning` -> morning.json.
  static String azkarCategory(String key) => 'assets/json/azkar/$key.json';
}

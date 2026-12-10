abstract final class AppRoutes {
  AppRoutes._();

  // Main tabs
  static const String homeView = '/home';
  static const String adhkarView = '/azkar';
  static const String quranReaderView = '/quran/reader';
  static const String settingsView = '/settings';

  // Azkar tasbeeh
  static const String zikrListView = '/azkar/:categoryKey';
  static const String customAzkarFormView = '/custom-zikr-form';
  static const String zikrFormView = '/zikr-form';
  static const String customAzkarView = '/custom-azkar-list';
  static const String categoryParam = 'categoryKey';
  static const String tasbeehView = '/tasbeeh';

  // Qibla
  static const String qiblaView = '/qibla';

  // Salawat repeat
  static const String salawatRepeatView = '/salawat-repeat';
}

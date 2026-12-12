abstract final class AppRoutes {
  // Main tabs
  static const String homeView = '/home';
  static const String azkarTasbeehHomeView = '/azkar';
  static const String quranView = '/quran/reader';
  static const String settingsView = '/settings';

  // Azkar tasbeeh
  static const String categoryParam = 'categoryKey';
  static const String customAzkarFormCategoryIdParam = 'categoryId';
  static const String zikrListView = '/azkar/:$categoryParam';
  static const String zikrFormView = '/zikr-form';
  static const String customAzkarFormView = '/custom-zikr-form';
  static const String customAzkarListView = '/custom-azkar-list';
  static const String tasbeehView = '/tasbeeh';

  // Qibla
  static const String qiblaView = '/qibla';

  // Salawat repeat
  static const String salawatRepeatView = '/salawat-repeat';

  // Maktaba
  static const String maktabaView = '/maktaba';
  static const String maktabaBookIdParam = 'bookId';
  static const String maktabaSectionParam = 'section';
  static const String maktabaSectionNumberParam = 'sectionNumber';
  static const String maktabaOffsetParam = 'offset';
  static const String maktabaReaderView = '/maktaba/read/:$maktabaBookIdParam';
}

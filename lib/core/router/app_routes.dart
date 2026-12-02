abstract final class AppRoutes {
  // Main tabs
  static const String homeView = '/home';
  static const String adhkarView = '/azkar';
  static const String quranReaderView = '/quran/reader';
  static const String settingsView = '/settings';

  // Azkar tasbeeh
  static const String zikrListView = '/azkar/:categoryKey';
  static const String customAzkarFormView = '/custom-zikr-form';
  static const String customAzkarView = '/custom-azkar-list';
  static const String categoryParam = 'categoryKey';
  static const String tasbeehView = '/tasbeeh';

  // Qibla
  static const String qiblaView = '/qibla';

  // Maktaba
  static const String maktabaView = '/maktaba';
  static const String maktabaBooksView = '/maktaba/books/:categoryKey';
  static const String maktabaBookDetailsView = '/maktaba/book/:bookId';
  static const String maktabaReaderView = '/maktaba/reader/:bookId';
  static const String maktabaTafsirSurahsView = '/maktaba/tafsir/:tafsirSlug';
  static const String maktabaTafsirView =
      '/maktaba/tafsir/:tafsirSlug/:surahNumber';
  static const String maktabaSearchView = '/maktaba/search';
  static const String maktabaMyBooksView = '/maktaba/my-books';
  static const String maktabaSettingsView = '/maktaba/settings';
  static const String bookIdParam = 'bookId';
  static const String tafsirSlugParam = 'tafsirSlug';
  static const String surahNumberParam = 'surahNumber';

  // Builds the maktaba paths
  static String maktabaBooksPath(String categoryKey) =>
      '/maktaba/books/${Uri.encodeComponent(categoryKey)}';

  static String maktabaTafsirSurahsPath(String slug) =>
      '/maktaba/tafsir/${Uri.encodeComponent(slug)}';

  static String maktabaTafsirPath(String slug, int surah) =>
      '${maktabaTafsirSurahsPath(slug)}/$surah';

  static String maktabaReaderPath(String bookId) =>
      '/maktaba/reader/${Uri.encodeComponent(bookId)}';

  static String maktabaBookDetailsPath(String bookId) =>
      '/maktaba/book/${Uri.encodeComponent(bookId)}';
}

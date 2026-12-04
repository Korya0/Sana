abstract final class MaktabaConstants {
  // Bundled catalog
  static const String catalogAsset = 'assets/json/maktaba/openiti.json';

  // Local cache box, separate from the app settings box
  static const String cacheBoxName = 'maktaba_cache';
  static const String cacheKeyPrefix = 'text:';

  // Network
  static const String userAgent = 'sana-maktaba';
  static const Duration downloadTimeout = Duration(minutes: 3);

  // Open sources
  static const String quranUrl =
      'https://raw.githubusercontent.com/fawazahmed0/quran-api/1/editions/'
      'ara-quranuthmanihaf.json';

  // Builds a tafsir surah URL
  static String tafsirUrl(String slug, int surah) =>
      'https://raw.githubusercontent.com/spa5k/tafsir_api/main/tafsir/'
      '$slug/$surah.json';

  // Builds a hadith section URL
  static String hadithSectionUrl(String edition, int section) =>
      'https://raw.githubusercontent.com/fawazahmed0/hadith-api/1/editions/'
      '$edition/sections/$section.json';

  // Builds an OpenITI file URL
  static String openitiUrl(String path) =>
      'https://raw.githubusercontent.com/OpenITI/RELEASE/master/$path';

  // raw.githubusercontent.com/{owner}/{repo}/{ref}/{path}
  //   -> cdn.jsdelivr.net/gh/{owner}/{repo}@{ref}/{path}
  static String mirrorUrl(String url) {
    final match = RegExp(
      r'^https://raw\.githubusercontent\.com/([^/]+)/([^/]+)/([^/]+)/(.+)$',
    ).firstMatch(url);
    if (match == null) return url;
    return 'https://cdn.jsdelivr.net/gh/${match.group(1)}/${match.group(2)}'
        '@${match.group(3)}/${match.group(4)}';
  }

  // Search and book limits
  static const int searchLimit = 200;
  static const int passageSearchLimit = 300;
  static const int largeBookKb = 15 * 1024;

  // Large texts are downloaded in 1 MB byte ranges, one part at a time
  static const int downloadChunkBytes = 1024 * 1024;
}

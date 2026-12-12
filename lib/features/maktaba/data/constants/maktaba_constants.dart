abstract final class MaktabaConstants {
  // Bundled catalog of the OpenITI corpus rows.
  static const String catalogAsset = 'assets/json/maktaba/openiti.json';

  // Network
  static const String userAgent = 'sana-maktaba';
  static const Duration requestTimeout = Duration(seconds: 30);

  // Open sources, pinned to the commits the parsers were verified against.
  // OpenITI RELEASE holds the book files; the hadith API holds the collections.
  static const String openitiCommit =
      'cfc4157a3cf2054c0888f133970a4eaa3e22e58c';
  static const String hadithCommit = 'df57907be35291c91ad6a6691180e22ca9920784';

  // Builds a hadith section URL
  static String hadithSectionUrl(String edition, int section) =>
      'https://raw.githubusercontent.com/fawazahmed0/hadith-api/'
      '$hadithCommit/editions/$edition/sections/$section.json';

  // Builds an OpenITI file URL
  static String openitiUrl(String path) =>
      'https://raw.githubusercontent.com/OpenITI/RELEASE/$openitiCommit/$path';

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

  // Search and list limits
  static const int searchLimit = 200;
  static const int passageSearchLimit = 300;
}

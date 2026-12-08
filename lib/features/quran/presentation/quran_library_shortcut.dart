/// A shortcut into one of the Quran library menu tabs.
///
/// The menu has three tabs in the full library (index, search, bookmarks) but
/// only two in the single-surah bar (search, bookmarks), so a shortcut keeps
/// its meaning and resolves to an index for the actual bar instead of storing
/// a raw index that only fits one layout.
enum QuranLibraryShortcut {
  tab,
  quranSearch,
  quranBookmarks;

  /// Index of this shortcut in a menu bar with [tabCount] tabs.
  ///
  /// Returns null when the requested tab does not exist (the index tab in the
  /// two-tab single-surah bar) so the caller can ignore the shortcut instead
  /// of opening a different tab.
  int? tabIndexFor(int tabCount) {
    final hasIndexTab = tabCount > 2;
    return switch (this) {
      tab => hasIndexTab ? 0 : null,
      quranSearch => hasIndexTab ? 1 : 0,
      quranBookmarks => hasIndexTab ? 2 : 1,
    };
  }
}

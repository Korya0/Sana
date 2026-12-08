import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

void main() {
  group('QuranLibraryShortcut', () {
    test('maps to the three-tab full library bar', () {
      expect(QuranLibraryShortcut.tab.tabIndexFor(3), 0);
      expect(QuranLibraryShortcut.quranSearch.tabIndexFor(3), 1);
      expect(QuranLibraryShortcut.quranBookmarks.tabIndexFor(3), 2);
    });

    test('maps to the two-tab single-surah bar without shifting tabs', () {
      expect(QuranLibraryShortcut.quranSearch.tabIndexFor(2), 0);
      expect(QuranLibraryShortcut.quranBookmarks.tabIndexFor(2), 1);
    });

    test('ignores the index shortcut when the bar has no index tab', () {
      expect(QuranLibraryShortcut.tab.tabIndexFor(2), isNull);
    });

    test('never returns an index the menu controller rejects', () {
      for (final shortcut in QuranLibraryShortcut.values) {
        for (final tabCount in [2, 3, 4]) {
          final index = shortcut.tabIndexFor(tabCount);
          expect(
            index == null || (index >= 0 && index <= 2),
            isTrue,
            reason: '$shortcut must fit the 0-2 menu controller range',
          );
        }
      }
    });
  });
}

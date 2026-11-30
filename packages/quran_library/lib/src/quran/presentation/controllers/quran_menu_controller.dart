part of '/quran.dart';

/// Opens the Quran library menu from a host-app control.
class QuranMenuController {
  void Function(int initialTabIndex)? _openMenu;
  int? _pendingTabIndex;
  bool _isDisposed = false;

  /// Opens the menu at the requested tab (index, search, or bookmarks).
  void openMenu({int initialTabIndex = 0}) {
    if (_isDisposed) {
      throw StateError('QuranMenuController has been disposed.');
    }
    if (initialTabIndex < 0 || initialTabIndex > 2) {
      throw RangeError.range(initialTabIndex, 0, 2, 'initialTabIndex');
    }

    final openMenu = _openMenu;
    if (openMenu == null) {
      _pendingTabIndex = initialTabIndex;
      return;
    }

    openMenu(initialTabIndex);
  }

  void _attach(void Function(int initialTabIndex) openMenu) {
    if (_isDisposed) {
      throw StateError('QuranMenuController has been disposed.');
    }
    _openMenu = openMenu;
    final pendingTabIndex = _pendingTabIndex;
    _pendingTabIndex = null;
    if (pendingTabIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openMenu?.call(pendingTabIndex);
      });
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _openMenu = null;
    _pendingTabIndex = null;
  }
}

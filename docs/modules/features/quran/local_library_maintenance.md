# Local Quran Library Maintenance

The app uses a vendored copy of `quran_library` in `packages/quran_library`
instead of the hosted dependency. The package metadata currently tracks
`quran_library` 5.0.1
([upstream repository](https://github.com/alheekmahlib/quran_library)).
The app must keep using the local path dependency in the root `pubspec.yaml`.

The app only imports the package barrel (`package:quran_library/quran_library.dart`); the `lib/src/...` paths below are package-internal patch locations, not app imports.

## Intentional Local Changes

Keep these app-specific changes when merging an upstream release:

- `lib/quran.dart` includes the `QuranMenuController` part.
- `lib/src/quran/presentation/controllers/quran_menu_controller.dart`
  exposes a controller for opening the existing menu at the index, search, or
  bookmarks tab. It safely handles a request made before the toolbar attaches.
- `lib/src/pages/quran_library_screen.dart` accepts and forwards the controller
  to the top bar.
- `lib/src/quran/presentation/widgets/tabs/quran_top_bar.dart` exposes
  `QuranLibraryIcon` and `QuranLibraryIconType` for reusing the package's menu,
  auto-scroll, and fonts SVG assets. It also supports a separately sized back
  icon, a compact bold label with an independent color, and a vertical content
  offset below it. The menu-opening method accepts an initial tab, and the
  Tajweed action respects `showTajweedButton`.
- `lib/src/quran/data/models/styles_models/index_tab_style.dart` and
  `lib/src/quran/presentation/widgets/tabs/index_tab_widget.dart` allow the
  host app to tint the surah-number SVG with its primary color while choosing
  a separate, contrast-safe number color.
- `lib/src/quran/presentation/widgets/tabs/bookmark_tab_widget.dart` expands
  bookmark groups that contain saved items when opened and keeps the row
  chevron pointing left in the app's RTL layout.
- `lib/src/audio/controller/surah_state.dart` tracks whether the user has
  requested ayah playback. `lib/src/pages/quran_library_screen.dart` exposes
  `isShowAudioSliderOnlyAfterAyahPlayback` so the host can keep the bottom
  player hidden during ordinary page taps; the app enables this option.
  `lib/src/audio/controller/extensions/ayah_ctrl_extension.dart` activates
  and clears the request state as ayah playback starts or fails.
  `lib/src/quran/presentation/controllers/quran/quran_getters.dart` clears
  the request when the user deselects the ayah.
- `lib/src/tasmee/controller/tasmee_ctrl.dart` migrates a saved online engine
  selection to the local engine and refreshes the control after checking model
  availability.
- `lib/src/tasmee/presentation/widgets/tasmee_settings_sheet.dart` presents
  a centered offline-download prompt with an animated download button and
  progress/readiness states; it does not show an engine selector. A successful
  download can signal the microphone-triggered flow to start recording.
- `lib/src/tasmee/presentation/widgets/tasmee_control_widget.dart` provides
  compact captions for tasmee actions and opens model settings before recording
  when the local model is missing. `TasmeeStyle` supplies the captions.
- `lib/src/quran/data/models/styles_models/ayah_menu_style.dart` and
  `lib/src/quran/presentation/widgets/ayah_menu_dialog.dart` support compact
  captions for audio, tafsir, copy, and the bookmark-color group. The app
  supplies its Arabic labels through `AyahMenuStyle.copyWith`. Action captions
  have the icon size as a minimum width but are no longer clipped to it, so
  labels such as «صوت» and «تفسير» render in full. The app sets a smaller
  `iconSize` and `actionLabelFontSize` for this overlay. A divider is also
  shown between the copy action and the bookmark-color group, matching the
  other action separators.
- The host app hides the built-in menu and Tajweed buttons and uses its own
  labeled controls. The app-owned index control opens the package's existing
  bottom sheet through `QuranMenuController`; it does not search the widget
  tree or interact with a `TabController` discovered at runtime. The app places
  the fonts control beside the index, and groups tasmee and auto-scroll on the
  left with state labels and the app's disabled text/icon colors. It uses
  `AppActionToolbarDivider` between the app-bar actions and shows «رجوع» below
  the package back icon.

## Upgrade Procedure

1. Select and record the intended upstream package version before changing the
   vendored source.
2. Compare that release with the current local package. Merge upstream changes
   into the local copy; do not replace the package directory wholesale.
3. Reapply and review every intentional change listed above. Update this guide
   whenever a local patch is added, removed, or materially changed.
4. Review package dependencies, platform plugin files, licenses, and bundled
   assets against upstream. Preserve required package files and app-specific
   assets.
5. Update the local package version and resolve the app's dependency lockfile
   with `flutter pub get`.
6. Format and run static analysis on the package and app. Run the app tests for the affected areas (`flutter test test/features/quran`).
7. Verify that `pubspec.yaml` still points to `packages/quran_library` and that
   the requested toolbar behavior remains implemented by public APIs.

# Quran

> **Last reviewed:** 2026-12-07
> **Status:** In development
> **Status note:** Closed 2026-11-30 by developer confirmation; reopened as In development by developer decision on 2026-12-07.

## Purpose & Scope
- **Goal:** Let users open the existing Quran library from the Home screen using a start-reading button and return to Home from the reader.
- **Out of scope:** The app does not display or manage last-read information; the Quran library retains its existing behavior. There is no Quran bottom-nav tab.

## Sources of Truth
- `lib/core/router/features/quran_router.dart`
- `lib/core/router/views/home_view.dart`
- `lib/features/quran/presentation/widgets/quran_reading_section.dart`
- `lib/features/quran/presentation/views/quran_view.dart`
- `lib/features/quran/presentation/widgets/quran_help/quran_help_dialog.dart`
- `lib/features/quran/presentation/cubits/quran/quran_cubit.dart`

## Local Library Maintenance

The Quran library is maintained as a local package so the app can customize its
toolbar without depending on widget-tree inspection. Before changing or
upgrading it, follow the required [local library maintenance guide](local_library_maintenance.md).

## Architecture & Flow

```mermaid
flowchart LR
  Home[Home screen] --> Landing[Quran reading section]
  Landing -->|Start reading| Reader[Quran library screen]
  Reader -->|Back button| Home
  Reader -->|Tasmee action| Permission[App microphone permission flow]
  Permission -->|Granted| Tasmee[Tasmee mode]
```

The reader remains the existing `QuranView`, now declared as a top-level pushed route by `quran_router.dart` (the Qibla pattern). Pushing it covers the whole shell, so the bottom navigation disappears automatically and Back returns to whichever shell branch the user was on, normally Home. The reading section is a reusable `QuranReadingSection` widget mounted by `HomeView`, which follows the single `CustomScrollView` template. It uses `AppSectionHeader` and a fixed `AppActionToolbar` for its four icon-and-label actions. Reader shortcuts use the local library's public menu icon and controller to open the existing bottom sheet at the requested tab.

## Edge Cases & Limitations
- **Reader initialization:** Opening the reader runs `QuranCubit.initialize()` once per open. The app shows no loading UI of its own while `QuranLibrary.init` runs - the library's own indicator is the only one (see Decisions D-001); a failure shows an inline error with a retry button that resets the cubit and initializes again. Concurrent initialize/retry calls are ignored while one run is in flight, and nothing is emitted after the cubit is closed.
- **Shortcut entry:** Home pushes the reader with a `QuranLibraryShortcut` extra (`tab` = index, `quranSearch` = search, `quranBookmarks` = bookmarks). The router ignores an extra of another type. The reader opens the requested menu tab after the first frame, and a request made before the toolbar attaches is queued by `QuranMenuController`. Shortcuts store the tab's meaning, not a raw index: the index is resolved against the bar's tab count (3 in the full library; in the 2-tab single-surah bar search and bookmarks shift down and the index shortcut is ignored rather than opening the wrong tab).
- **Leaving the reader:** When the reader route is disposed, an active auto-scroll is stopped, tasmee mode is exited, and Quran audio (ayah or surah playback) is stopped so nothing keeps playing without visible controls. The audio controller is only touched when it already exists.
- **Microphone permission:** Tasmee mode checks permission before activation. The app presents its microphone rationale, requests permission, directs users who deny the request to app settings, and rechecks when returning from settings. The sheet header (titled «التسميع» with a close action) matches the Azkar permission sheets' header; its body is a hand-rolled `Flexible` + `SingleChildScrollView` in `quran_view.dart`, unlike the shared `AppSheetBody` those sheets use. The permission sheet closes its own route on success, so it cannot pop the reader if it was already dismissed.
- **Reader toolbar:** The library back button uses the app's back-arrow asset and shows «رجوع» beneath it, matching the index and fonts controls' icon and label sizes and the label's theme-aware text color. It appears before the app-owned index action. Dividers separate neighboring controls. The fonts control sits beside the index; tasmee and auto-scroll are grouped on the left with the same compact icon and label sizing as the index and fonts. Their captions read «تسميع مفعل/معطل» and «التمرير مفعل/معطل», using the app's disabled text and icon colors while inactive. The index, auto-scroll, and fonts actions reuse the library's original SVG icons.
- **Tasmee model:** The settings sheet centers a short offline-download message and animated download button, without an engine selector. It shows download progress/readiness, and saved server selections are migrated to local mode. If recording is requested before the model is ready, a successful download from the settings sheet starts recording automatically; opening settings from the gear does not.
- **Tasmee controls:** Small captions identify the settings/download, result, visibility, retry, and recording actions without widening the control bar.
- **Library toolbar customization:** The app hides the library's built-in menu and Tajweed controls. Its own index action opens the same library bottom sheet through `QuranMenuController`; the local package also honors `showTajweedButton`.
- **Index number contrast:** The surah-number SVG uses the app's primary color, while its numeral uses the app's matching on-primary color in both light and dark themes.
- **Bookmarks:** Only bookmark colors containing saved items are listed. Each non-empty color group opens expanded, and its navigation chevron is kept left-facing in RTL.
- **Ayah actions:** The compact selection overlay labels audio, tafsir, copy, and the shared bookmark-color group without changing the icon actions.
- **Home reading guide:** The «إرشادات» action at the end of `QuranReadingSection` opens `QuranHelpDialog` on demand to illustrate ayah long-press, tasmee mode, and auto-scroll.
- **Ayah audio:** The selection overlay offers single-ayah playback. The library's bottom audio controls appear only after ayah playback is requested, and include reciter selection, seeking, previous/next ayah, and play/pause. Ordinary Quran-page taps do not reveal the audio controls; clearing the ayah selection ends the audio-control session.
- **Toolbar layout:** The Quran toolbar is fixed and does not scroll. Its four actions retain their minimum widths, while available horizontal space is distributed between them.
- **Home reading layout:** The «قراءة القرآن» section is aligned to the top of the safe area inside a `CustomScrollView`. Its icons use the app's primary icon color (green in light mode and gold in dark mode).
- **Reading actions:** Each action uses a transparent, centered `AppIconLabelButton` with a single-line marquee label. The «ابدأ القراءة» action opens the reader directly and uses a wider fixed item (`AppSize.w72`) so its longer label fits without marquee; the other actions request their matching library tabs at the standard width. The tap floor is the unscaled `AppConstants.minTapTarget` and is not clamped by an outer `SizedBox`.

## Decisions

### D-001: No app-owned loading UI for the Quran reader
- **Decision:** While `QuranLibrary.init` runs, the Quran route shows nothing of its own (an empty scaffold); the library's own loading indicator is the only one.
- **Reason:** Developer decision on 2026-12-07 - the library already provides an indicator, so a duplicated app skeleton is rejected.
- **Rejected alternatives:** The custom `QuranLoadingSkeleton` (deleted).
- **Date:** 2026-12-07
- **Status:** Active

## Testing
- Unit: `test/features/quran/domain/use_cases/initialize_quran_use_case_test.dart`, `test/features/quran/presentation/cubits/quran/quran_cubit_test.dart`, `test/features/quran/presentation/quran_library_shortcut_test.dart` — success/failure paths, emitted states, single-run guard, retry (including recovery after a failure), closed cubit, and shortcut-to-tab mapping for the 3-tab and 2-tab bars.
- Widget: `test/core/router/views/home_view_test.dart`, `test/features/quran/presentation/views/quran_view_test.dart`, `test/features/quran/presentation/widgets/quran_reading_section_test.dart` — rendering, tap floor, shortcut extra passed to the reader route, retry tap, accessibility guidelines, `extentAfter == 0` at 320×640 and 400×900 with/without a 47 px top inset and at scaler 1.5, plus a tall-content positive case.
- Integration (proposed, open task tracked in `docs/backlog.md`): the journeys listed under Integration Tests (proposed) in `spec.md`. `integration_test/` is not present in the repository.
- Gates: `flutter analyze` and `flutter test` must be green.

## Screenshots

Full gallery: [`screenshots/quran/`](../../../../screenshots/quran/). Every frame exists as a `_light.png` / `_dark.png` pair, captured from `rebuild/develop @ 78475faa`.

### Reader
| State | Light | Dark |
|---|---|---|
| `reader_ready` | <img src="../../../../screenshots/quran/reader_ready_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_ready_dark.png" width="150"> |
| `reader_error` | <img src="../../../../screenshots/quran/reader_error_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_error_dark.png" width="150"> |
| `reader_controls_hidden` | <img src="../../../../screenshots/quran/reader_controls_hidden_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_controls_hidden_dark.png" width="150"> |
| `reader_auto_scroll` | <img src="../../../../screenshots/quran/reader_auto_scroll_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_auto_scroll_dark.png" width="150"> |
| `reader_auto_scroll_paused` | <img src="../../../../screenshots/quran/reader_auto_scroll_paused_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_auto_scroll_paused_dark.png" width="150"> |
| `reader_fonts_dialog` | <img src="../../../../screenshots/quran/reader_fonts_dialog_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_fonts_dialog_dark.png" width="150"> |
| `reader_fonts_tajweed` | <img src="../../../../screenshots/quran/reader_fonts_tajweed_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_fonts_tajweed_dark.png" width="150"> |

### Ayah actions
| State | Light | Dark |
|---|---|---|
| `reader_ayah_menu` | <img src="../../../../screenshots/quran/reader_ayah_menu_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_ayah_menu_dark.png" width="150"> |
| `reader_ayah_audio` | <img src="../../../../screenshots/quran/reader_ayah_audio_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_ayah_audio_dark.png" width="150"> |
| `reader_ayah_tafsir` | <img src="../../../../screenshots/quran/reader_ayah_tafsir_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_ayah_tafsir_dark.png" width="150"> |
| `reader_ayah_bookmarked` | <img src="../../../../screenshots/quran/reader_ayah_bookmarked_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_ayah_bookmarked_dark.png" width="150"> |
| `reader_ayah_bookmark_colors` | <img src="../../../../screenshots/quran/reader_ayah_bookmark_colors_light.png" width="150"> | <img src="../../../../screenshots/quran/reader_ayah_bookmark_colors_dark.png" width="150"> |

### Index
| State | Light | Dark |
|---|---|---|
| `index_surahs` | <img src="../../../../screenshots/quran/index_surahs_light.png" width="150"> | <img src="../../../../screenshots/quran/index_surahs_dark.png" width="150"> |
| `index_juz` | <img src="../../../../screenshots/quran/index_juz_light.png" width="150"> | <img src="../../../../screenshots/quran/index_juz_dark.png" width="150"> |

### Bookmarks
| State | Light | Dark |
|---|---|---|
| `bookmarks_empty` | <img src="../../../../screenshots/quran/bookmarks_empty_light.png" width="150"> | <img src="../../../../screenshots/quran/bookmarks_empty_dark.png" width="150"> |
| `bookmarks_filled` | <img src="../../../../screenshots/quran/bookmarks_filled_light.png" width="150"> | <img src="../../../../screenshots/quran/bookmarks_filled_dark.png" width="150"> |

### Search
| State | Light | Dark |
|---|---|---|
| `search_empty` | <img src="../../../../screenshots/quran/search_empty_light.png" width="150"> | <img src="../../../../screenshots/quran/search_empty_dark.png" width="150"> |
| `search_no_results` | <img src="../../../../screenshots/quran/search_no_results_light.png" width="150"> | <img src="../../../../screenshots/quran/search_no_results_dark.png" width="150"> |
| `search_results` | <img src="../../../../screenshots/quran/search_results_light.png" width="150"> | <img src="../../../../screenshots/quran/search_results_dark.png" width="150"> |

### Help
| State | Light | Dark |
|---|---|---|
| `quran_help_1` | <img src="../../../../screenshots/quran/quran_help_1_light.png" width="150"> | <img src="../../../../screenshots/quran/quran_help_1_dark.png" width="150"> |
| `quran_help_2` | <img src="../../../../screenshots/quran/quran_help_2_light.png" width="150"> | <img src="../../../../screenshots/quran/quran_help_2_dark.png" width="150"> |
| `quran_help_3` | <img src="../../../../screenshots/quran/quran_help_3_light.png" width="150"> | <img src="../../../../screenshots/quran/quran_help_3_dark.png" width="150"> |

Not captured yet (needs a real device for the microphone and the tasmee engine): `reader_tasmee_mode`, `tasmee_settings_sheet`, `tasmee_result_sheet`, `microphone_permission_sheet`, `microphone_denied`, `quran_view_tasmee_recording`, `reader_word_info`. `reader_loading` is intentionally not captured: the route renders an empty scaffold while the library initializes (D-001).

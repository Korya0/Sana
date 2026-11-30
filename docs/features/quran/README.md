# Quran

> **Last reviewed:** 2026-11-30
> **Status:** In development

## Purpose & Scope
- **Goal:** Let users open the existing Quran library from the Home screen using a start-reading button and return to Home from the reader.
- **Out of scope:** The app does not display or manage last-read information; the Quran library retains its existing behavior. There is no Quran bottom-nav tab.

## Sources of Truth
- `lib/core/router/features/quran_router.dart`
- `lib/core/widgets/views/home_view.dart`
- `lib/features/quran/presentation/widgets/quran_reading_section.dart`
- `lib/features/quran/presentation/views/quran_view.dart`
- `lib/features/quran/presentation/cubits/quran/quran_cubit.dart`
- `lib/core/services/microphone/microphone_permission_service.dart`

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
- **Reader initialization:** Opening the reader retains the existing QuranCubit initialization and error/retry flow; this navigation change does not add preloading.
- **Reader toolbar:** The library back button uses the app's back-arrow asset and shows «رجوع» beneath it, matching the index and fonts controls' icon and label sizes and the label's theme-aware text color. It appears before the app-owned index action. Dividers separate neighboring controls. The fonts control sits beside the index; tasmee and auto-scroll are grouped on the left with the same compact icon and label sizing as the index and fonts. Their captions read «تسميع مفعل/معطل» and «التمرير مفعل/معطل», using the app's disabled text and icon colors while inactive. The index, auto-scroll, and fonts actions reuse the library's original SVG icons.
- **Microphone permission:** Tasmee mode checks permission before activation. The app presents its microphone rationale, requests permission, directs users who deny the request to app settings, and rechecks when returning from settings.
- **Tasmee model:** The settings sheet centers a short offline-download message and animated download button, without an engine selector. It shows download progress/readiness, and saved server selections are migrated to local mode. If recording is requested before the model is ready, a successful download from the settings sheet starts recording automatically; opening settings from the gear does not.
- **Tasmee controls:** Small captions identify the settings/download, result, visibility, retry, and recording actions without widening the control bar.
- **Library toolbar customization:** The app hides the library's built-in menu and Tajweed controls. Its own index action opens the same library bottom sheet through `QuranMenuController`; the local package also honors `showTajweedButton`.
- **Index number contrast:** The surah-number SVG uses the app's primary color, while its numeral uses the app's matching on-primary color in both light and dark themes.
- **Bookmarks:** Only bookmark colors containing saved items are listed. Each non-empty color group opens expanded, and its navigation chevron is kept left-facing in RTL.
- **Ayah actions:** The compact selection overlay labels audio, tafsir, copy, and the shared bookmark-color group without changing the icon actions.
- **Ayah audio:** The selection overlay offers single-ayah playback. The library's bottom audio controls appear only after ayah playback is requested, and include reciter selection, seeking, previous/next ayah, and play/pause. Ordinary Quran-page taps do not reveal the audio controls; clearing the ayah selection ends the audio-control session.
- **Shared toolbar:** `AppActionToolbar` accepts a non-empty list, inserts separators automatically, supports horizontal and vertical layouts, and can spread horizontal items across the available width.
- **Toolbar layout:** The Quran toolbar is fixed and does not scroll. Its four actions retain their minimum widths, while available horizontal space is distributed between them.
- **Home reading layout:** The «قراءة القرآن» section is aligned to the top of the safe area inside a `CustomScrollView`. Its icons use the app's primary icon color (green in light mode and gold in dark mode).
- **Reading actions:** Each action uses a transparent, centered `AppIconLabelButton` with a single-line marquee label. The «ابدأ قراءة» action opens the reader directly and uses a wider fixed item (`AppSize.w88`) so its longer label fits without marquee; the other actions request their matching library tabs at the standard width. The tap floor is the unscaled `AppConstants.minTapTarget` and is not clamped by an outer `SizedBox`.
- **Last-read position:** The app does not show or manage last-read details. Existing library behavior remains unchanged.

## Testing
- Unit: `test/features/quran/domain/use_cases/initialize_quran_use_case_test.dart`, `test/features/quran/presentation/cubits/quran/` — success/failure paths, emitted states, retry, closed cubit.
- Widget: `test/core/widgets/views/home_view_test.dart`, `test/features/quran/presentation/views/quran_view_test.dart`, `test/features/quran/presentation/widgets/` — rendering, tap floor, `extentAfter == 0` at 320×640 and 400×900 with/without a 47 px top inset and at scaler 1.5, plus a tall-content positive case.
- Integration: `integration_test/quran_flow_test.dart` — Home → reader → Home → shortcut.
- Gates: `flutter analyze` and `flutter test` must be green; `flutter test integration_test/quran_flow_test.dart` runs on a device.

## Screenshots
Pending developer capture after the Home migration and the section title, label and width change. Capture every file below under `screenshots/quran/` and replace any stale image from the old tab:

- Home reading section: `home_reading_section_light.png`, `home_reading_section_dark.png`
- Reader top bar: `quran_reader_top_bar_light.png`, `quran_reader_top_bar_dark.png`
- Reader loading/initial (blank, no app skeleton): `quran_reader_loading_light.png`, `quran_reader_loading_dark.png`
- Reader error: `quran_reader_error_light.png`, `quran_reader_error_dark.png`
- Microphone permission: `quran_microphone_permission_light.png`, `quran_microphone_permission_dark.png`
- Microphone denied: `quran_microphone_denied_light.png`, `quran_microphone_denied_dark.png`
- Fonts dialog: `quran_fonts_dialog_light.png`, `quran_fonts_dialog_dark.png`
- Ayah action captions (audio / tafsir / copy / bookmarks): `quran_ayah_actions_light.png`, `quran_ayah_actions_dark.png`
- Index sheet: `quran_index_sheet_light.png`, `quran_index_sheet_dark.png`
- Search sheet: `quran_search_sheet_light.png`, `quran_search_sheet_dark.png`
- Bookmarks sheet: `quran_bookmarks_sheet_light.png`, `quran_bookmarks_sheet_dark.png`

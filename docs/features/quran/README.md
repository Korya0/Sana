# Quran

> **Last reviewed:** 2026-11-30
> **Status:** In development

## Purpose & Scope
- **Goal:** Let users open the existing Quran library from the Quran tab using a continue-reading button and return to the tab from the reader.
- **Out of scope:** The app does not display or manage last-read information; the Quran library retains its existing behavior.

## Sources of Truth
- `lib/core/router/app_router.dart`
- `lib/core/widgets/navigation/main_view.dart`
- `lib/core/widgets/toolbars/app_action_toolbar.dart`
- `lib/features/quran/presentation/views/quran_home_view.dart`
- `lib/features/quran/presentation/views/quran_view.dart`
- `lib/core/services/microphone/microphone_permission_service.dart`
- `lib/core/widgets/views/app_permission_state.dart`
- `lib/core/theme/icons/app_icons.dart`
- `packages/quran_library/`

## Local Library Maintenance

The Quran library is maintained as a local package so the app can customize its
toolbar without depending on widget-tree inspection. Before changing or
upgrading it, follow the required [local library maintenance guide](local_library_maintenance.md).

## Architecture & Flow

```mermaid
flowchart LR
  Tab[Quran tab] --> Landing[Quran reading section]
  Landing -->|Start reading| Reader[Quran library screen]
  Reader -->|Back button| Landing
  Reader -->|Tasmee action| Permission[App microphone permission flow]
  Permission -->|Granted| Tasmee[Tasmee mode]
```

The reader remains the existing `QuranView`; the landing page is the Quran branch's initial route and pushes the reader as a child route. The app bottom navigation is hidden while the reader route is active. The landing page uses `AppSectionHeader` and a fixed `AppActionToolbar` for its four icon-and-label actions. Reader shortcuts use the local library's public menu icon and controller to open the existing bottom sheet at the requested tab.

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
- **Quran landing layout:** The «قراءة القرآن» section is aligned to the top of the safe area. Its icons use the app's primary icon color (green in light mode and gold in dark mode).
- **Landing actions:** Each Quran reading action uses a transparent, centered `AppIconLabelButton` with a single-line marquee label. The «ابدأ قراءة» action opens the reader directly and uses a wider fixed item (`AppSize.w88`) so its longer label fits without marquee; the other actions request their matching library tabs at the standard width.
- **Last-read position:** The app does not show or manage last-read details. Existing library behavior remains unchanged.

## Screenshots
Pending developer capture after reviewing the updated screens:
- Quran tab landing (re-capture needed after the section title, label, and width change): `screenshots/quran/quran_tab_landing_light.png` and `screenshots/quran/quran_tab_landing_dark.png`
- Quran reader app bar: `screenshots/quran/quran_reader_back_button_light.png` and `screenshots/quran/quran_reader_back_button_dark.png`

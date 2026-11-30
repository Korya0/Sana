# Quran

> **Last reviewed:** 2026-11-30
> **Status:** In development

## Purpose & Scope
- **Goal:** Let users open the existing Quran library from the Quran tab using a continue-reading button and return to the tab from the reader.
- **Out of scope:** The app does not display or manage last-read information; the Quran library retains its existing behavior.

## Sources of Truth
- `lib/core/router/app_router.dart`
- `lib/core/widgets/navigation/main_view.dart`
- `lib/features/quran/presentation/views/quran_home_view.dart`
- `lib/features/quran/presentation/views/quran_view.dart`
- `lib/core/constants/app_strings.dart`
- `lib/core/theme/icons/app_icons.dart`

## Architecture & Flow

```mermaid
flowchart LR
  Tab[Quran tab] --> Landing[Quran landing card]
  Landing -->|Continue reading| Reader[Quran library screen]
  Reader -->|Back button| Landing
```

The reader remains the existing `QuranView`; the landing page is the Quran branch's initial route and pushes the reader as a child route. The app bottom navigation is hidden while the reader route is active. The landing card's list, search, and bookmark shortcuts pass a requested tab to the reader.

## Edge Cases & Limitations
- **Reader initialization:** Opening the reader retains the existing QuranCubit initialization and error/retry flow; this navigation change does not add preloading.
- **Back button customization:** The library retains its app bar layout and back action; the app supplies a matching SVG through `QuranTopBarStyle`.
- **Theme tinting:** The library applies its current theme color to the back SVG, so one shared asset is used for light and dark themes.
- **Shortcut tab selection:** The package does not expose a public menu-opening or initial-tab API. The app locates the rendered menu button and three-tab controller; this depends on the package toolbar's widget order and tab count. It shows an error if either cannot be found.
- **Last-read position:** The app does not show or manage last-read details. Existing library behavior remains unchanged.

## Screenshots
Pending developer capture after reviewing the updated screens:
- Quran tab landing: `screenshots/quran/quran_tab_landing_light.png` and `screenshots/quran/quran_tab_landing_dark.png`
- Quran reader app bar: `screenshots/quran/quran_reader_back_button_light.png` and `screenshots/quran/quran_reader_back_button_dark.png`

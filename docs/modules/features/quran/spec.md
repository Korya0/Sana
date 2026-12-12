# Spec: Quran

> **Status:** In progress (closed 2026-11-30 by developer confirmation; reopened 2026-12-07)
> **Created:** 2026-11-30
> **Updated:** 2026-12-07
> **Note:** Closed by developer request on 2026-11-30 by developer confirmation; reopened 2026-12-07. Screenshots were provided by the developer (reader, index/list, tasmee; light/dark) and documented in the feature README and root README.

## Goal
Let users open the existing Quran library from the Home screen using a start-reading button and return to Home from the reader.

---

## Part 1: Requirements

### Home screen
> **Change 2026-11-30 (developer):** The section title changed from «أدوات سريعة» to «قراءة القرآن» and the first action label from «أكمل» to «ابدأ القراءة»; that action now uses a wider fixed item so its label fits. The Quran bottom-nav tab and its landing view were removed: the four actions now live on the Home screen, and the reader is a pushed route outside the shell. The requirements below reflect the updated behavior.

- [x] The Home screen shows a «قراءة القرآن» section with four icon actions labeled «ابدأ القراءة», «الفهرس», «الفواصل», and «إرشادات».
- [x] Tapping «ابدأ القراءة» opens the existing Quran library screen.
- [x] The Home screen presents the four actions in a bordered toolbar with separators between adjacent actions.
- [x] The fixed toolbar does not scroll; its four actions keep their minimum width and share available spacing.
- [x] Quran quick-action icons and labels remain consistently centered, use no filled action background, and keep each label on one moving line when it exceeds its available width.
- [x] Tapping each shortcut opens the Quran reader and selects its matching library bottom-sheet tab.
- [x] Tapping «إرشادات» opens the three-page `QuranHelpDialog` (ayah long-press, tasmee, auto-scroll).

### Reader
- [x] The Quran library app bar shows a back button that returns to the Home screen.
- [x] The Quran library back button displays «رجوع» below an icon matching the index and fonts controls' size, with a matching compact bold label and theme-aware text color.
- [x] The reader provides app-styled tasmee, auto-scroll, and font controls; its index action opens the library's existing menu at the selected tab.
- [x] The fonts control sits beside the index, with tasmee and auto-scroll grouped on the left; their labels and colors reflect active state.
- [x] The reader reuses the library's original menu, auto-scroll, and fonts icons; the built-in Tajweed action is hidden.
- [x] The index surah-number SVG uses the app primary color and its number remains readable in both themes.
- [x] Bookmark groups with saved items open expanded, and their navigation chevron points left in RTL.
- [x] The ayah selection overlay labels audio, tafsir, copy, and the bookmark-color group with compact captions; captions render in full (no clipping) and the overlay uses smaller icon/label sizing.
- [x] Ayah audio offers single-ayah playback; the library audio controls appear only after ayah playback is requested, not on ordinary Quran-page taps, and clearing the ayah selection ends that audio-control session.
- [x] Tasmee mode checks microphone permission first, requests it through the app permission flow, and directs denied users to settings with a recheck on return.
- [x] Tasmee settings expose only the local offline model; a saved server selection is migrated to local mode, and a successful download opened from the microphone action starts recording automatically.
- [x] Tasmee toolbar actions have compact captions under their icons without widening the control bar.
- [x] The Quran reader hides the app's bottom navigation bar while open.
- [x] The Quran library screen keeps its existing content and error behavior; initial loading shows no app skeleton while the library initializes (developer-requested 2026-11-30).

## Part 2: Quality assurance
- [x] Verify that every feature file has complete unit and widget test coverage. (Unit/widget tests added for Quran cubit/use case, loading/error states, reader view, home reading section, and home view; `flutter test` passes.)
- [ ] A full integration test suite covers the complete feature flows. (`integration_test/quran_flow_test.dart` is not present in the repository.)
  > **Note 2026-12-07 (review):** `integration_test/` is not present in the repository, so this file could not be verified. The journeys are re-listed under Integration Tests (proposed) below.
- [x] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every feature screen and state, including dialogs and bottom sheets. (Developer-confirmed closure 2026-11-30; scroll/error fit covered by widget tests.)
- [x] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every feature screen and state. (Developer-confirmed closure 2026-11-30.)
- [ ] Capture screenshots for every feature screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/quran/` at the repository root. (44 flat `.png` files delivered directly under `screenshots/quran/`, named `<state>_light.png` / `<state>_dark.png`; the remaining frames are listed under Screenshots (expected) below.)
- [x] Organize and reference the feature screenshots in the root `README.md` and the feature `docs/modules/features/quran/README.md`. (Gallery added to both READMEs.)
- [x] Review all related docs and READMEs before closing the feature. (Docs updated for home migration, testing, local library maintenance, screenshot gallery, and the 2026-11-30 closure.)

### Integration Tests (proposed)
- [ ] Home → «ابدأ القراءة» → reader opens → back returns to Home.
- [ ] Home shortcut («الفهرس», «الفواصل») → reader opens at the matching library menu tab.
- [ ] Reader → tasmee action with microphone permission granted → tasmee mode activates and its controls appear.
- [ ] Reader → tasmee action with microphone permission denied → permission sheet → open settings → return → permission rechecked.
- [ ] Reader → long-press an ayah → play → ayah audio controls appear → clear the selection → controls disappear.

### Screenshots (expected)
Delivered captures are 44 flat `.png` files directly under `screenshots/quran/`, named `<state>_light.png` / `<state>_dark.png` (no subfolders, no `.jpeg`). The entries below are the genuinely missing states from the feature README's not-captured list, with the same flat naming; `reader_loading` is intentionally not captured (see the README, D-001):
- [ ] `screenshots/quran/reader_tasmee_mode_light.png`
- [ ] `screenshots/quran/reader_tasmee_mode_dark.png`
- [ ] `screenshots/quran/tasmee_settings_sheet_light.png`
- [ ] `screenshots/quran/tasmee_settings_sheet_dark.png`
- [ ] `screenshots/quran/tasmee_result_sheet_light.png`
- [ ] `screenshots/quran/tasmee_result_sheet_dark.png`
- [ ] `screenshots/quran/microphone_permission_sheet_light.png`
- [ ] `screenshots/quran/microphone_permission_sheet_dark.png`
- [ ] `screenshots/quran/microphone_denied_light.png`
- [ ] `screenshots/quran/microphone_denied_dark.png`
- [ ] `screenshots/quran/quran_view_tasmee_recording_light.png`
- [ ] `screenshots/quran/quran_view_tasmee_recording_dark.png`
- [ ] `screenshots/quran/reader_word_info_light.png`
- [ ] `screenshots/quran/reader_word_info_dark.png`

---

## Out of Scope
- The app does not display or manage last-read information; the Quran library retains its existing behavior.
- Changes to Quran reader controls beyond the specified ayah audio behavior, including an ayah-specific repeat control, and changes to the library's existing initialization and error flow.
- ~~Automated tests during this implementation phase; testing is deferred until developer approval.~~ (Removed 2026-11-30: the developer now requires full unit, widget, and integration coverage before the feature can be closed.)

## Future Work
These are deliberately deferred and will each get their own spec when the developer approves them:
- A dedicated **tasmee' plan** before expanding tasmee' behavior.
- A dedicated **khatmat plan** before adding khatmat tracking.

# Spec: Quran

> **Status:** In progress
> **Created:** 2026-11-30
> **Note:** All requirements start unchecked and require developer verification.

## Goal
Let users open the existing Quran library from the Quran tab using a continue-reading button and return to the tab from the reader.

---

## Requirements

### Quran tab
> **Change 2026-11-30 (developer):** The section title changed from «أدوات سريعة» to «قراءة القرآن» and the first action label from «أكمل» to «ابدأ قراءة»; that action now uses a wider fixed item so its label fits. The requirements below reflect the updated copy.

- [ ] The Quran tab shows a «قراءة القرآن» section with four icon actions labeled «ابدأ قراءة», «الفهرس», «بحث», and «الفواصل».
- [ ] Tapping «ابدأ قراءة» opens the existing Quran library screen.
- [ ] The Quran tab presents the four actions in a bordered toolbar with separators between adjacent actions.
- [ ] The fixed toolbar does not scroll; its four actions keep their minimum width and share available spacing.
- [ ] Quran quick-action icons and labels remain consistently centered, use no filled action background, and keep each label on one moving line when it exceeds its available width.
- [ ] Tapping each shortcut opens the Quran reader and selects its matching library bottom-sheet tab.

### Reader navigation
- [ ] The Quran library app bar shows a back button that returns to the Quran tab.
- [ ] The Quran library back button displays «رجوع» below an icon matching the index and fonts controls' size, with a matching compact bold label and theme-aware text color.
- [ ] The reader provides app-styled tasmee, auto-scroll, and font controls; its index action opens the library's existing menu at the selected tab.
- [ ] The fonts control sits beside the index, with tasmee and auto-scroll grouped on the left; their labels and colors reflect active state.
- [ ] The reader reuses the library's original menu, auto-scroll, and fonts icons; the built-in Tajweed action is hidden.
- [ ] The index surah-number SVG uses the app primary color and its number remains readable in both themes.
- [ ] Bookmark groups with saved items open expanded, and their navigation chevron points left in RTL.
- [ ] The ayah selection overlay labels audio, tafsir, copy, and the bookmark-color group with compact captions that do not increase its horizontal width.
- [ ] Ayah audio offers single-ayah playback; the library audio controls appear only after ayah playback is requested, not on ordinary Quran-page taps, and clearing the ayah selection ends that audio-control session.
- [ ] Tasmee mode checks microphone permission first, requests it through the app permission flow, and directs denied users to settings with a recheck on return.
- [ ] Tasmee settings expose only the local offline model; a saved server selection is migrated to local mode, and a successful download opened from the microphone action starts recording automatically.
- [ ] Tasmee toolbar actions have compact captions under their icons without widening the control bar.
- [ ] The Quran reader hides the app's bottom navigation bar while open.
- [ ] The Quran library screen keeps its existing content, initialization, and error behavior.

## Part 2: Quality assurance
- [ ] Verify that every feature file has complete unit and widget test coverage.
- [ ] A full integration test suite covers the complete feature flows.
- [ ] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every feature screen and state, including dialogs and bottom sheets.
- [ ] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every feature screen and state.
- [ ] Capture screenshots for every feature screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/quran/` at the repository root.
- [ ] Organize and reference the feature screenshots in the root `README.md` and the feature `docs/features/quran/README.md`.
- [ ] Review all related docs and READMEs before closing the feature.

## Out of Scope
- The app does not display or manage last-read information; the Quran library retains its existing behavior.
- Changes to Quran reader controls beyond the specified ayah audio behavior, including an ayah-specific repeat control, and changes to the library's existing initialization and error flow.
- Automated tests during this implementation phase; testing is deferred until developer approval.

# Spec: Quran

> **Status:** In progress
> **Created:** 2026-11-30
> **Note:** All requirements start unchecked and require developer verification.

## Goal
Let users open the existing Quran library from the Quran tab using a continue-reading button and return to the tab from the reader.

---

## Requirements

### Quran tab
- [ ] The Quran tab shows an «أدوات سريعة» section with four icon actions labeled «أكمل», «الفهرس», «بحث», and «الفواصل».
- [ ] Tapping «أكمل» opens the existing Quran library screen.
- [ ] The Quran tab presents the four actions in a bordered toolbar with separators between adjacent actions.
- [ ] The fixed toolbar does not scroll; its four actions keep their minimum width and share available spacing.
- [ ] Quran quick-action icons and labels remain consistently centered, use no filled action background, and keep each label on one moving line when it exceeds its available width.
- [ ] Tapping each shortcut opens the Quran reader and selects its matching library bottom-sheet tab.

### Reader navigation
- [ ] The Quran library app bar shows a back button that returns to the Quran tab.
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
- Changes to other Quran reader controls or the library's existing initialization and error flow.
- Automated tests during this implementation phase; testing is deferred until developer approval.

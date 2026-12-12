# Spec: Azkar reading — home, reader, copying, and font size

> **Status:** In progress
> **Parent spec:** [Azkar & Tasbeeh spec](../spec.md)

Requirements below were moved verbatim from the parent spec (same text, same `[x]`/`[ ]` state). Part numbers refer to the original spec structure.

## Home screen (Part 1)

- [x] The home screen shows azkar categories in a responsive grid, each with an icon and a name.
- [x] Azkar categories use a plain icon above a centered two-line title, and the grid fades in over 200 ms (skipped under reduce motion); loading uses a skeleton.
- [x] The azkar section header carries the options action (the home screen has no app bar); the options sheet remains the entry to management.
- [x] Custom azkar categories appear before built-in categories in the grid.
- [ ] The home azkar options sheet shows custom-azkar management and the shared inline settings for haptic feedback, volume-button counting, and font size. Creating a custom azkar category is done from the custom azkar management screen (including its empty state and the in-list create action when items exist), and creation may also be offered from relevant empty states.
- [x] A dedicated screen lists saved custom or modified azkar categories, shows an empty state when there are none, and provides entry points to add or edit them.
- [x] Long-pressing a category opens actions relevant to that category, such as edit, restore the original built-in content when applicable, and delete when applicable.

## Reading screen (Part 1)

- [ ] Choosing a category opens the reading screen with one focused zikr card at a time; the screen itself never scrolls, while long zikr content may scroll inside its card.
- [ ] An animated dotted strip above the card fills by completed azkar; a centered label above it states how many azkar have been read out of the total.
- [ ] Previous/next controls navigate between azkar; reaching the end returns to the first incomplete zikr when any remain.
- [ ] Each card centers the zikr text, separates any virtue section with a divider, aligns virtue text to the reading direction, and keeps copy in a compact outlined chip at the card's top-right.
- [ ] The app's circular counter and icon-only decrement/reset controls sit together in one outlined pill, beside the inline counting hint.
- [ ] Reaching the target fades to the next zikr card automatically without a horizontal slide.
- [ ] I can decrement one repetition or reset the current zikr counter without a confirmation message.
- [ ] One three-dot app-bar action opens a sheet with the shared inline settings and contextual actions for the current category, such as edit, restore the original built-in content, or delete a custom category.
- [x] Trying to exit reading with started but incomplete progress shows an exit confirmation; if there is no started incomplete progress, exit proceeds without confirmation.
- [x] When all azkar in the current reading session are completed, the app shows completion feedback and closes the reading screen automatically.

## Copying (Part 1)

- [x] I can copy an azkar item as formatted text, including its category and optional virtue.

## Font size settings (Part 1)

- [ ] The shared settings section shows the font-size slider and live text preview directly below the haptic and volume-button counting controls.
- [x] The chosen font size is applied to azkar texts and is restored when I reopen the app.

## Home (Part 4 refinement)

> Part 4 requirements refine Parts 1–3. Where they conflict with an older line, Part 4 wins until the older line is reconciled. The tasbeeh-card lines from this Part 4 Home group are in [tasbeeh.md](tasbeeh.md).

- [x] ~~The app-bar header stays as it is (developer decision: no change).~~ Removed on 2026-11-18: the home screen has no app bar, and the options icon moved to the azkar section header.
- [x] The tab root never shows a back arrow, because it has no screen to return to.
- [x] The options sheet lists custom-azkar management and the shared reading settings rows; creation is reached from management.
- [x] Long-press category sheets show icons beside "استعادة الأصل" and "حذف".

## Reading (Part 4 refinement)

- [x] Reset and copy actions have identical sizes side by side.
- [x] The reading options sheet shows icons beside "استعادة الأصل" and "حذف".

## Reading (Part 5 confirmed behaviors)

- [ ] Completing a zikr repetition cross-fades to the first incomplete zikr card.
- [x] Auto-completion feedback and automatic closing of the reading screen happen only when the current reading session becomes fully completed by normal progress (not when edits to the category content make the session appear complete).
- [x] Copying a zikr item produces formatted text that includes the category title and the zikr text, and includes the virtue as a labeled section when a virtue is present.

## Out of scope (reading topic)

Topic-scoped items carried from the parent spec; the full list remains in [../spec.md](../spec.md).

- Saving daily reading progress between sessions.

## Quality assurance

Evidence types for this topic (see the parent spec for feature-wide QA status):

- Cubit/repository tests for home/reader state and settings persistence; widget tests for each home and reader state, including sheets and dialogs.
- Integration coverage of the reading completion and exit-confirmation flows listed in the parent spec.
- Responsiveness across sizes, orientations, and text scale; animation and reduced-motion behavior for the reader and home grid.
- Screenshots: delivered gallery rendered in [../README.md](../README.md) under Azkar home and Zikr list (`screenshots/azkar/`). Not yet captured: `home_options_sheet_volume_button_enabled`.

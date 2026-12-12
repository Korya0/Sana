# Spec: Azkar & Tasbeeh

> **Status:** In progress
> **Created:** 2026-11-15
> **Revised:** 2026-12-08 — corrected stale UI descriptions (category grid, empty-tasbeeh card, permission steps), removed the bead-arc, centered-chip, and tasbeeh-undo requirements, aligned wording with `AppStrings`, and added the missing screenshot and integration-test entries. Earlier revision (2026-12-07): added the proposed integration-test list and expected screenshots; documented reminder consistency, restore-keeps-reminder, deterministic fallback and delivery guidance; dropped the removed font-size sheet. Earlier revision (2026-12-05): reminder requirements were added on 2026-11-28; the azkar reader and tasbeeh screen now share focused reading-card patterns.
> **Note:** Per project rules, `[x]` means implemented and verified in the running app by the developer. The reminder and shared-settings requirements remain unverified.
> **Split:** Requirements were split by topic into `specs/` (see Topic specs below); requirement texts and `[x]` states were moved verbatim. The former expected-screenshots inventory was replaced by the delivered gallery (see Screenshots below).

## Goal
Let users browse and read azkar with a simple counter, create and manage their own azkar categories, and count tasbeeh freely, all locally and without an account.

## Topic specs

- [reading.md](specs/reading.md) — home grid, zikr reader, copying, and font-size settings (29 requirements).
- [custom-azkar.md](specs/custom-azkar.md) — custom category and zikr form, built-in overrides, restore/delete (17 requirements).
- [tasbeeh.md](specs/tasbeeh.md) — tasbeeh card, counter screen, counter behavior, and item management (34 requirements).
- [reminders.md](specs/reminders.md) — reminder scope, form, system behavior, and shared notification integration (25 requirements).

Cross-cutting requirements that span topics remain in this index under Shared requirements (43 requirements).

## Screenshots

Delivered gallery: [`screenshots/azkar/`](../../../../screenshots/azkar/), rendered in the feature [README.md](README.md) Screenshots section (70 files, each frame as a light/dark pair). Topic screenshot evidence is referenced from each topic spec's Quality assurance section.

Not captured yet (per the README; Android device needed): `edit_target_count_sheet`, `home_options_sheet_volume_button_enabled`, `reminder_sheet_exact_alarm`, `reminder_sheet_permission_required`, `reminder_sheet_permission_denied`, `tasbeeh_error` (plus `azkar_home_tasbeeh_card_error` if the card strip differs).

---

## Shared requirements

### Haptic feedback (Part 3)

- [x] Each tap on a counter gives light haptic feedback.
- [x] Completing an item gives a distinct haptic feedback.
- [x] I can turn haptic feedback off.

### Counting with volume buttons (Android only) (Part 3)

> All requirements below were confirmed personally by the developer on 2026-11-19. Implemented on Android; iPhone is deferred (see Out of Scope).
> **Change (2026-11-19):** the developer asked to enable the setting automatically on first open on Android; it was originally specified as off by default.

- [x] There is a setting to count with the volume buttons; it is enabled automatically on Android the first time the app is opened, and an explicit choice to turn it off is kept across restarts.
- [x] The setting is visible on every platform, but on non-Android platforms it is disabled and explains that it is available on Android only.
- [x] When it is on, and a counter screen (reading or tasbeeh) is open with the app in the foreground, pressing volume up adds one count.
- [x] On the reading screen, the volume buttons count the first incomplete zikr.
- [x] When it is on, and a counter screen is open with the app in the foreground, pressing volume down subtracts one count.
- [x] The count never goes below zero.
- [x] While counting this way, the device volume does not change.
- [x] When the setting is off, or I leave the counter screens, the volume buttons behave normally.

### Validation (Part 4)

- [x] Every text field requires at least 3 Arabic letters; one-character and punctuation-only values are rejected.
- [x] Duplicate category names and duplicate tasbeeh texts are rejected.
- [x] Counts are capped at 9999 in the field validator, the cubit and stored data.

### Bottom sheets (Part 4)

- [x] Every bottom sheet shows its title at the start of the header, beside a close (`X`) icon when it opens over a screen or a back icon when it opens from another bottom sheet.
- [x] Form bottom sheets show a text Save action at the end of the header and have no Save/Cancel buttons at the bottom.
- [x] The header Save action stays disabled until the form fields are valid.
- [x] The close/back control asks before discarding unsaved changes.

### Data and sync consistency (Part 5)

- [x] After I open or complete actions that can change azkar or tasbeeh data (such as editing, adding, deleting, restoring, or opening screens), the app refreshes the relevant lists and screens so I see the latest saved state when I return.
- [x] My saved azkar/tasbeeh data remains usable after app restart, and quick or repeated saves do not lose the latest saved changes.

### Quality assurance (Part 7)

- [ ] A full integration test suite covers the complete feature flows.
- [ ] Add and run focused unit and widget tests for the shared settings section and its use in the home, tasbeeh, and reading-screen sheets before commit.
- [ ] Run the Azkar reminder integration test after the reminder sheet changes.
- [ ] Reverify responsiveness, reduced-motion behavior, and screenshots for the changed reminder/settings sheets and shared overlay routes.
- [ ] Re-run the Azkar per-file coverage audit after adding the shared settings section.
- [x] Verify that every azkar feature file has complete unit and widget test coverage. *(Approved by the developer on 2026-11-20; counts not restated (see test run output).)*
- [x] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every azkar screen and state, including dialogs and bottom sheets. *(Confirmed personally by the developer in full, 2026-11-21.)*
- [x] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every azkar screen and state. *(Developer-approved in this revision; keep evidence/screenshots as needed during final closure.)*
- [x] Capture screenshots for every azkar screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/azkar/` at the repository root. *(Confirmed personally by the developer in full, 2026-11-21.)*
- [x] Organize and reference the azkar screenshots in the root `README.md` and `docs/modules/features/azkar/README.md`. *(Confirmed personally by the developer in full, 2026-11-21.)*
- [x] Review all related docs and READMEs before closing the feature. *(Confirmed personally by the developer in full, 2026-11-21.)*

### Integration Tests (proposed) (Part 7)

Only the critical, stable user journeys; run on a device/emulator.

- [ ] Create a custom category with one zikr, find it first on the home grid, read it to completion, and see the reader close with completion feedback.
- [ ] Edit a built-in category (change one target count, add one zikr), keep reading in the same session with progress preserved, then restore the original content.
- [ ] Add a tasbeeh from a preset, count it, reopen the app, and see the saved count and target again.
- [ ] Open the shared settings sheet from the home, tasbeeh and reader surfaces, change font size and haptics, and see both values after an app restart.
- [ ] With notification permission granted: create a reminder, edit its time and weekdays, then delete it; deleting the category also removes its reminder.
- [ ] Start reading, count one zikr, try to leave, cancel the exit confirmation, and continue from the same progress.
- [ ] Long-press a custom category to edit it, then long-press a built-in category to restore its original content, and long-press again to delete a custom category.
- [ ] Open a saved tasbeeh, use the counter pill to decrement one and then reset to zero, then edit and delete the item from the list sheet.
- [ ] Open the reminder sheet with notification permission denied, then delete an existing reminder from the denied sheet.
- [ ] Add reminders to five eligible categories, then confirm the sixth category is blocked by the limit message.
- [ ] Create a free-mode tasbeeh with no target, count through 1000, and confirm the displayed count wraps to 0 while the ring stays full.
- [ ] Copy a zikr that has a virtue and confirm the copied text contains the category, the zikr, and the labeled virtue.

---

## Out of Scope
Decided by the developer; not part of this spec for now.
- AI-generated azkar (no plan for it at the moment).
- Saving daily reading progress between sessions.
- Time-based category suggestions on the home screen (users need stable places).
- Statistics and streaks.
- Search and favorites (about 20 categories; not needed).
- Backup/export of custom azkar (cannot be done at this stage).
- Sharing azkar as an image, link, or importable format.
- Keeping the screen on (not now).
- Cloud sync and accounts.
- Counting with the volume buttons while the app is in the background or the screen is locked (the buttons only work while a counter screen is open in the foreground).
- Volume-button counting on iOS, desktop, and web (Android-only for now; the setting is shown disabled elsewhere, and iPhone support is deferred).

## Open Questions

None. Notification behavior is defined in `docs/modules/services/notifications/spec.md`.

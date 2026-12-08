# Spec: Azkar & Tasbeeh

> **Status:** In progress
> **Created:** 2026-11-15
> **Revised:** 2026-12-08 — corrected stale UI descriptions (category grid, empty-tasbeeh card, permission steps), removed the bead-arc, centered-chip, and tasbeeh-undo requirements, aligned wording with `AppStrings`, and added the missing screenshot and integration-test entries. Earlier revision (2026-12-07): added the proposed integration-test list and expected screenshots; documented reminder consistency, restore-keeps-reminder, deterministic fallback and delivery guidance; dropped the removed font-size sheet. Earlier revision (2026-12-05): reminder requirements were added on 2026-11-28; the azkar reader and tasbeeh screen now share focused reading-card patterns.
> **Note:** Per project rules, `[x]` means implemented and verified in the running app by the developer. The reminder and shared-settings requirements remain unverified.

## Goal
Let users browse and read azkar with a simple counter, create and manage their own azkar categories, and count tasbeeh freely, all locally and without an account.

---

## Part 1: Azkar

### Home screen
- [x] The home screen shows azkar categories in a responsive grid, each with an icon and a name.
- [x] Azkar categories use a plain icon above a centered two-line title, and the grid fades in over 200 ms (skipped under reduce motion); loading uses a skeleton.
- [x] The azkar section header carries the options action (the home screen has no app bar); the options sheet remains the entry to management.
- [x] Custom azkar categories appear before built-in categories in the grid.
- [ ] The home azkar options sheet shows custom-azkar management and the shared inline settings for haptic feedback, volume-button counting, and font size. Creating a custom azkar category is done from the custom azkar management screen (including its empty state and the in-list create action when items exist), and creation may also be offered from relevant empty states.
- [x] A dedicated screen lists saved custom or modified azkar categories, shows an empty state when there are none, and provides entry points to add or edit them.
- [x] Long-pressing a category opens actions relevant to that category, such as edit, restore the original built-in content when applicable, and delete when applicable.

### Reading screen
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

### Custom azkar
- [x] I can create a custom azkar category with a name and one or more azkar items, each with text and a target count; required fields are validated before saving.
- [x] When adding or editing a zikr item, I can add its virtue (فضل الذكر) and edit it.
- [ ] Adding or editing a zikr opens a dedicated full-screen form and returns to the category editor without losing its draft.
- [x] I can add, edit, and remove azkar items within a custom or edited category before saving, subject to the category's editing constraints.
- [x] A saved custom azkar category appears in the azkar categories and is still there after closing and reopening the app.
- [x] I can edit a custom azkar category, including its name, its azkar items, and each item's target count.
- [x] I can edit a built-in category's content; the built-in category name stays unchanged, original non-removable items can have their target count edited but cannot be removed, and items I added can be edited or removed.
- [x] Saving edits while reading applies the updated content to the current reading session and preserves per-item counter progress, keeping each count within the updated target.
- [x] I can delete a custom azkar category after a confirmation message.
- [x] I can restore a modified built-in category to its original bundled content after a confirmation message.
- [x] Closing a create or edit form or sheet with unsaved changes shows a confirmation to discard changes.
- [x] I can reorder the azkar items within a single category by dragging from the edit screen.

### Copying
- [x] I can copy an azkar item as formatted text, including its category and optional virtue.

### Font size settings
- [ ] The shared settings section shows the font-size slider and live text preview directly below the haptic and volume-button counting controls.
- [x] The chosen font size is applied to azkar texts and is restored when I reopen the app.

---

## Part 2: Tasbeeh

### Tasbeeh card on the home screen
- [x] A full-width tasbeeh card appears above the azkar categories.
- [ ] When I have no saved tasbeeh items, the home card and tasbeeh screen share the same initial card: the title is "السبحة", the hint is "اختر ذكر", the three preset chips are shown, and "إنشاء سبحة" opens the custom-tasbeeh form.

### Tasbeeh screen
- [x] The tasbeeh has its own screen.
- [ ] When I have no saved tasbeeh items, the screen reuses the initial home tasbeeh card with the same title, hint, preset chips, and create action.
- [x] Below the app bar, the "قائمة السبح" action opens a sheet listing saved tasbeeh items; "إنشاء سبحة" opens the create form.
- [ ] The loaded screen itself does not scroll; long tasbeeh text scrolls only inside the reading card.
- [ ] The loaded screen reuses the reading card layout, with a copy chip, a centered text area, and the counter controls below; the tasbeeh entity has no virtue field, so it shows no virtue section.
- [ ] Edit and delete appear as icon-only actions inside the reading card.
- [ ] The app bar 3-dot icon opens the shared inline settings section (font size, haptics, volume-button counting).

### Counter
- [x] The tasbeeh text and counter appear together inside a card matching the reading-mode zikr card.
- [x] The zikr and counter are centered together in the available reading area; long text scrolls within that area.
- [x] The circular counter displays the remaining count when a target exists and shows completion at the target.
- [x] Tapping the circular counter increases the count.
- [x] After reaching a target, the next tap starts a new counting cycle at one.
- [x] I can count freely without a target.
- [x] A target count accepts at most four digits, and free counting stops at 9999.
- [ ] The circular counter, decrement control, and full-reset control appear together in an outlined pill beside the counting hint.

### Managing tasbeeh items
- [x] Each tasbeeh item keeps its own independent counter.
- [x] Saving a tasbeeh collapses repeated whitespace in its text to single spaces.
- [x] The custom tasbeeh text field accepts at most 500 characters.
- [x] Counts and targets are still there after closing and reopening the app.
- [x] The bottom sheet provides item actions to edit or delete a saved tasbeeh.
- [x] I can edit the target of a tasbeeh item.
- [ ] I can decrement or fully reset the counter directly from the counter pill; neither action opens a menu or dialog.

> **Change (2026-11-20):** reset controls in both cards use two visible actions (minus = decrement one, refresh with `0` = full reset). The old tap/long-press difference, a tasbeeh confirmation dialog and an extra app-bar reset icon were rejected.
- [x] I can edit my custom tasbeeh items.
- [x] I can delete my custom tasbeeh items after a confirmation message.

---

## Part 3: Shared counter behavior (reader and tasbeeh)

### Haptic feedback
- [x] Each tap on a counter gives light haptic feedback.
- [x] Completing an item gives a distinct haptic feedback.
- [x] I can turn haptic feedback off.

### Counting with volume buttons (Android only)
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

---

## Part 4: UI refinement (2026-11-18)

> **Note:** These requirements refine the screens in Parts 1-3. Where they conflict with an older line, this Part wins until the older line is reconciled.

### Home
- [x] ~~The app-bar header stays as it is (developer decision: no change).~~ Removed on 2026-11-18: the home screen has no app bar, and the options icon moved to the azkar section header.
- [x] The tab root never shows a back arrow, because it has no screen to return to.
- [x] The options sheet lists custom-azkar management and the shared reading settings rows; creation is reached from management.
- [x] The saved-tasbeeh card shows the zikr on up to two lines and no remaining-count line.
- [x] The saved-tasbeeh card does not show a remaining-count line (for example, "remaining 0 of 3").
- [x] When no tasbeeh is saved, the card is titled "السبحة" and its header action is the "إنشاء سبحة" text button with an add icon. *(Updated 2026-12-08; see D-031 and D-038 in [decisions.md](decisions.md).)*
- [x] Long-press category sheets show icons beside "استعادة الأصل" and "حذف".

### Tasbeeh
- [x] Tasbeeh copy uses the "سبحة/سبح" wording everywhere; the selector field was removed in favour of "قائمة السبح".
- [x] The "إنشاء سبحة" action sits below the app bar with an add icon, beside "قائمة السبح".
- [x] The custom tasbeeh form's text field is labeled "نص السبحة".

### Custom azkar
- [x] The category name field is labeled "اسم قسم الأذكار".
- [x] The zikr text field keeps a fixed height and scrolls inside its box instead of growing with the content; no text field anywhere grows to fit its text.
- [x] The create action is a text+icon button in the body header (above the name field); there is no floating button.
- [x] Required fields show a red `*` mark, and optional fields show "(اختياري)".

### Reading
- [x] Reset and copy actions have identical sizes side by side.
- [x] The reading options sheet shows icons beside "استعادة الأصل" and "حذف".

### Validation
- [x] Every text field requires at least 3 Arabic letters; one-character and punctuation-only values are rejected.
- [x] Duplicate category names and duplicate tasbeeh texts are rejected.
- [x] Counts are capped at 9999 in the field validator, the cubit and stored data.

### Bottom sheets
- [x] Every bottom sheet shows its title at the start of the header, beside a close (`X`) icon when it opens over a screen or a back icon when it opens from another bottom sheet.
- [x] Form bottom sheets show a text Save action at the end of the header and have no Save/Cancel buttons at the bottom.
- [x] The header Save action stays disabled until the form fields are valid.
- [x] The close/back control asks before discarding unsaved changes.

---

## Part 5: Confirmed implemented behaviors (added 2026-11-19)

> Added based on implementation review and developer approval (2026-11-19). These behaviors are user-visible/testable outcomes already present in the current implementation.

### Reading
- [ ] Completing a zikr repetition cross-fades to the first incomplete zikr card.
- [x] Auto-completion feedback and automatic closing of the reading screen happen only when the current reading session becomes fully completed by normal progress (not when edits to the category content make the session appear complete).
- [x] Copying a zikr item produces formatted text that includes the category title and the zikr text, and includes the virtue as a labeled section when a virtue is present.

### Tasbeeh
- [x] When the tasbeeh screen opens while items are loading, it does not briefly show the empty preset/start state if saved items will be shown; the correct loaded state is shown once loading completes.
- [x] The tasbeeh item sheet allows me to edit or delete a shown saved tasbeeh item from the item list.

### Custom azkar management
- [x] The custom/modified azkar list avoids showing a loading skeleton for very fast loads to reduce visual flicker.

### Data and sync consistency
- [x] After I open or complete actions that can change azkar or tasbeeh data (such as editing, adding, deleting, restoring, or opening screens), the app refreshes the relevant lists and screens so I see the latest saved state when I return.
- [x] My saved azkar/tasbeeh data remains usable after app restart, and quick or repeated saves do not lose the latest saved changes.

---

## Part 6: Reminders (added 2026-11-28)

### Scope
- [ ] The user can add a reminder to any custom azkar category and to the four built-in daily categories: morning (`morning`), evening (`evening`), waking up (`waking_up`), and sleep (`sleep`); other built-in categories do not show the reminder option.
- [ ] The user can set the reminder time and choose which days it repeats.
- [ ] The user can edit or remove an existing reminder.
- [ ] An existing reminder can be removed from the permission or denied sheet even while notification permission is denied.
- [ ] Deleting an azkar category cancels all reminders attached to it.
- [ ] Restoring a built-in category keeps its reminder, because the category still exists after the restore.
- [ ] Saving a reminder stores it before scheduling its notification; a scheduling failure leaves no reminder without a schedule and no orphan notification (the previous reminder is restored or the new one is dropped and cancelled).
- [ ] Deleting a reminder removes its record before cancelling its notification, and a failed delete leaves the notification schedule untouched.

### Reminder form
- [ ] One row contains three sections: a centered, unboxed clock icon; a start-aligned column with the time label and selected time; and the time picker action.
- [ ] Save remains in the sheet header and is enabled only when the schedule is valid and differs from the values initially loaded.
- [ ] The weekday choices display four chips in the first row and three centered in the second row, ordered Saturday-first.
- [ ] All weekdays are selected by default for a new reminder, while editing preserves the saved selection.
- [ ] Permission and error content appears directly on the reminder sheet beneath its header, without an extra card.

### System behavior
- [ ] The app asks for notification and exact alarm permissions using the shared flow in `docs/modules/services/notifications/spec.md`.
- [ ] The reminder sheet keeps its title and close/back header visible while requesting notification permission, after permission is denied, and in error states.
- [ ] Reminders follow the shared scheduling and presentation rules in `docs/modules/services/notifications/spec.md`.
- [ ] At most five eligible azkar categories can have reminders, whether custom or from the four eligible built-in categories, chosen freely by the user.
- [ ] Each eligible category has at most one reminder schedule (one time across the selected weekdays).
- [ ] The user selects which days of the week a reminder repeats on (from Saturday to Friday; selecting all seven repeats every day).
- [ ] The app follows the battery-optimization guidance in `docs/modules/services/notifications/spec.md`.
- [ ] After notification permission is granted, the reminder sheet shows the battery-optimization guidance when the app is not exempt, and the exact-alarm guidance when exact alarms are unavailable on Android; each action requests the corresponding permission and rechecks.
- [ ] A failure while checking or requesting those permissions is shown to the user instead of being ignored.

---

## Part 7: Quality assurance

- [ ] A full integration test suite covers the complete feature flows.
- [ ] Add and run focused unit and widget tests for the shared settings section and its use in the home, tasbeeh, and reading-screen sheets before commit.
- [ ] Run the Azkar reminder integration test after the reminder sheet changes.
- [ ] Reverify responsiveness, reduced-motion behavior, and screenshots for the changed reminder/settings sheets and shared overlay routes.
- [ ] Re-run the Azkar per-file coverage audit after adding the shared settings section.
- [x] Verify that every azkar feature file has complete unit and widget test coverage. *(Developer-approved on 2026-11-20. Evidence: 120 source files / 132 test files / 0 files without tests; 584 unit and widget tests passing; 97.36% line coverage of `lib/features/azkar`.)*
- [x] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every azkar screen and state, including dialogs and bottom sheets. *(Confirmed personally by the developer in full, 2026-11-21.)*
- [x] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every azkar screen and state. *(Developer-approved in this revision; keep evidence/screenshots as needed during final closure.)*
- [x] Capture screenshots for every azkar screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/azkar/` at the repository root. *(Confirmed personally by the developer in full, 2026-11-21.)*
- [x] Organize and reference the azkar screenshots in the root `README.md` and `docs/modules/features/azkar/README.md`. *(Confirmed personally by the developer in full, 2026-11-21.)*
- [x] Review all related docs and READMEs before closing the feature. *(Confirmed personally by the developer in full, 2026-11-21.)*

### Integration Tests (proposed)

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

### Screenshots (expected)

Target naming: `screenshots/azkar/<screen>_<state>_<light|dark>.png`. Every entry is unchecked even when an older image exists, because the developer re-takes and confirms each frame.

#### Azkar + tasbeeh home

- [ ] `screenshots/azkar/home_tasbeeh_initial_light.png`
- [ ] `screenshots/azkar/home_tasbeeh_initial_dark.png`
- [ ] `screenshots/azkar/home_tasbeeh_loaded_light.png`
- [ ] `screenshots/azkar/home_tasbeeh_loaded_dark.png`
- [ ] `screenshots/azkar/home_tasbeeh_loading_light.png`
- [ ] `screenshots/azkar/home_tasbeeh_loading_dark.png`
- [ ] `screenshots/azkar/home_tasbeeh_counting_skeleton_light.png`
- [ ] `screenshots/azkar/home_tasbeeh_counting_skeleton_dark.png`
- [ ] `screenshots/azkar/home_tasbeeh_error_light.png`
- [ ] `screenshots/azkar/home_tasbeeh_error_dark.png`
- [ ] `screenshots/azkar/home_categories_loaded_light.png`
- [ ] `screenshots/azkar/home_categories_loaded_dark.png`
- [ ] `screenshots/azkar/home_categories_skeleton_light.png`
- [ ] `screenshots/azkar/home_categories_skeleton_dark.png`
- [ ] `screenshots/azkar/home_categories_empty_light.png`
- [ ] `screenshots/azkar/home_categories_empty_dark.png`
- [ ] `screenshots/azkar/home_categories_error_light.png`
- [ ] `screenshots/azkar/home_categories_error_dark.png`
- [ ] `screenshots/azkar/home_categories_partial_light.png`
- [ ] `screenshots/azkar/home_categories_partial_dark.png`
- [ ] `screenshots/azkar/home_options_sheet_light.png`
- [ ] `screenshots/azkar/home_options_sheet_dark.png`
- [ ] `screenshots/azkar/home_options_sheet_unsupported_light.png`
- [ ] `screenshots/azkar/home_options_sheet_unsupported_dark.png`
- [ ] `screenshots/azkar/home_tasbeeh_free_mode_light.png`
- [ ] `screenshots/azkar/home_tasbeeh_free_mode_dark.png`
- [ ] `screenshots/azkar/home_delete_category_dialog_light.png`
- [ ] `screenshots/azkar/home_delete_category_dialog_dark.png`
- [ ] `screenshots/azkar/home_restore_category_dialog_light.png`
- [ ] `screenshots/azkar/home_restore_category_dialog_dark.png`

#### Category actions sheet (long press)

- [ ] `screenshots/azkar/category_actions_custom_light.png`
- [ ] `screenshots/azkar/category_actions_custom_dark.png`
- [ ] `screenshots/azkar/category_actions_builtin_light.png`
- [ ] `screenshots/azkar/category_actions_builtin_dark.png`
- [ ] `screenshots/azkar/category_actions_with_reminder_light.png`
- [ ] `screenshots/azkar/category_actions_with_reminder_dark.png`

#### Azkar help dialog

- [ ] `screenshots/azkar/azkar_help_dialog_light.png`
- [ ] `screenshots/azkar/azkar_help_dialog_dark.png`
- [ ] `screenshots/azkar/azkar_help_dialog_last_step_light.png`
- [ ] `screenshots/azkar/azkar_help_dialog_last_step_dark.png`

#### Zikr reader

- [ ] `screenshots/azkar/reader_loading_light.png`
- [ ] `screenshots/azkar/reader_loading_dark.png`
- [ ] `screenshots/azkar/reader_reading_light.png`
- [ ] `screenshots/azkar/reader_reading_dark.png`
- [ ] `screenshots/azkar/reader_counter_completed_light.png`
- [ ] `screenshots/azkar/reader_counter_completed_dark.png`
- [ ] `screenshots/azkar/reader_empty_light.png`
- [ ] `screenshots/azkar/reader_empty_dark.png`
- [ ] `screenshots/azkar/reader_error_light.png`
- [ ] `screenshots/azkar/reader_error_dark.png`
- [ ] `screenshots/azkar/reader_exit_dialog_light.png`
- [ ] `screenshots/azkar/reader_exit_dialog_dark.png`
- [ ] `screenshots/azkar/reader_completion_toast_light.png`
- [ ] `screenshots/azkar/reader_completion_toast_dark.png`
- [ ] `screenshots/azkar/reader_actions_sheet_builtin_light.png`
- [ ] `screenshots/azkar/reader_actions_sheet_builtin_dark.png`
- [ ] `screenshots/azkar/reader_actions_sheet_custom_light.png`
- [ ] `screenshots/azkar/reader_actions_sheet_custom_dark.png`
- [ ] `screenshots/azkar/reader_actions_sheet_with_reminder_light.png`
- [ ] `screenshots/azkar/reader_actions_sheet_with_reminder_dark.png`

#### Reminder form sheet

- [ ] `screenshots/azkar/reminder_form_new_light.png`
- [ ] `screenshots/azkar/reminder_form_new_dark.png`
- [ ] `screenshots/azkar/reminder_form_existing_light.png`
- [ ] `screenshots/azkar/reminder_form_existing_dark.png`
- [ ] `screenshots/azkar/reminder_time_picker_light.png`
- [ ] `screenshots/azkar/reminder_time_picker_dark.png`
- [ ] `screenshots/azkar/reminder_permission_rationale_light.png`
- [ ] `screenshots/azkar/reminder_permission_rationale_dark.png`
- [ ] `screenshots/azkar/reminder_permission_denied_light.png`
- [ ] `screenshots/azkar/reminder_permission_denied_dark.png`
- [ ] `screenshots/azkar/reminder_error_light.png`
- [ ] `screenshots/azkar/reminder_error_dark.png`
- [ ] `screenshots/azkar/reminder_battery_optimization_light.png`
- [ ] `screenshots/azkar/reminder_battery_optimization_dark.png`
- [ ] `screenshots/azkar/reminder_exact_alarm_light.png`
- [ ] `screenshots/azkar/reminder_exact_alarm_dark.png`
- [ ] `screenshots/azkar/reminder_limit_toast_light.png`
- [ ] `screenshots/azkar/reminder_limit_toast_dark.png`

#### Custom azkar management list

- [ ] `screenshots/azkar/custom_list_loading_light.png`
- [ ] `screenshots/azkar/custom_list_loading_dark.png`
- [ ] `screenshots/azkar/custom_list_empty_light.png`
- [ ] `screenshots/azkar/custom_list_empty_dark.png`
- [ ] `screenshots/azkar/custom_list_with_items_light.png`
- [ ] `screenshots/azkar/custom_list_with_items_dark.png`
- [ ] `screenshots/azkar/custom_list_error_light.png`
- [ ] `screenshots/azkar/custom_list_error_dark.png`

#### Custom azkar form (category editor)

- [ ] `screenshots/azkar/custom_form_create_light.png`
- [ ] `screenshots/azkar/custom_form_create_dark.png`
- [ ] `screenshots/azkar/custom_form_edit_custom_light.png`
- [ ] `screenshots/azkar/custom_form_edit_custom_dark.png`
- [ ] `screenshots/azkar/custom_form_edit_builtin_light.png`
- [ ] `screenshots/azkar/custom_form_edit_builtin_dark.png`
- [ ] `screenshots/azkar/custom_form_reorder_light.png`
- [ ] `screenshots/azkar/custom_form_reorder_dark.png`
- [ ] `screenshots/azkar/custom_form_unsaved_dialog_light.png`
- [ ] `screenshots/azkar/custom_form_unsaved_dialog_dark.png`
- [ ] `screenshots/azkar/custom_form_target_count_sheet_light.png`
- [ ] `screenshots/azkar/custom_form_target_count_sheet_dark.png`
- [ ] `screenshots/azkar/custom_form_delete_item_dialog_light.png`
- [ ] `screenshots/azkar/custom_form_delete_item_dialog_dark.png`
- [ ] `screenshots/azkar/custom_form_item_actions_menu_light.png`
- [ ] `screenshots/azkar/custom_form_item_actions_menu_dark.png`
- [ ] `screenshots/azkar/custom_form_validation_errors_light.png`
- [ ] `screenshots/azkar/custom_form_validation_errors_dark.png`

#### Zikr form (full-screen add/edit)

- [ ] `screenshots/azkar/zikr_form_add_light.png`
- [ ] `screenshots/azkar/zikr_form_add_dark.png`
- [ ] `screenshots/azkar/zikr_form_edit_light.png`
- [ ] `screenshots/azkar/zikr_form_edit_dark.png`
- [ ] `screenshots/azkar/zikr_form_validation_errors_light.png`
- [ ] `screenshots/azkar/zikr_form_validation_errors_dark.png`
- [ ] `screenshots/azkar/zikr_form_unsaved_dialog_light.png`
- [ ] `screenshots/azkar/zikr_form_unsaved_dialog_dark.png`

#### Tasbeeh screen

- [ ] `screenshots/azkar/tasbeeh_screen_initial_light.png`
- [ ] `screenshots/azkar/tasbeeh_screen_initial_dark.png`
- [ ] `screenshots/azkar/tasbeeh_screen_loaded_light.png`
- [ ] `screenshots/azkar/tasbeeh_screen_loaded_dark.png`
- [ ] `screenshots/azkar/tasbeeh_screen_loading_light.png`
- [ ] `screenshots/azkar/tasbeeh_screen_loading_dark.png`
- [ ] `screenshots/azkar/tasbeeh_screen_error_light.png`
- [ ] `screenshots/azkar/tasbeeh_screen_error_dark.png`
- [ ] `screenshots/azkar/tasbeeh_screen_free_mode_light.png`
- [ ] `screenshots/azkar/tasbeeh_screen_free_mode_dark.png`
- [ ] `screenshots/azkar/tasbeeh_screen_free_mode_wrap_light.png`
- [ ] `screenshots/azkar/tasbeeh_screen_free_mode_wrap_dark.png`
- [ ] `screenshots/azkar/tasbeeh_list_sheet_light.png`
- [ ] `screenshots/azkar/tasbeeh_list_sheet_dark.png`
- [ ] `screenshots/azkar/tasbeeh_list_sheet_empty_light.png`
- [ ] `screenshots/azkar/tasbeeh_list_sheet_empty_dark.png`
- [ ] `screenshots/azkar/tasbeeh_form_add_light.png`
- [ ] `screenshots/azkar/tasbeeh_form_add_dark.png`
- [ ] `screenshots/azkar/tasbeeh_form_edit_light.png`
- [ ] `screenshots/azkar/tasbeeh_form_edit_dark.png`
- [ ] `screenshots/azkar/tasbeeh_form_validation_errors_light.png`
- [ ] `screenshots/azkar/tasbeeh_form_validation_errors_dark.png`
- [ ] `screenshots/azkar/tasbeeh_delete_dialog_light.png`
- [ ] `screenshots/azkar/tasbeeh_delete_dialog_dark.png`

#### Shared settings sheets

- [ ] `screenshots/azkar/reading_settings_sheet_light.png`
- [ ] `screenshots/azkar/reading_settings_sheet_dark.png`
- [ ] `screenshots/azkar/reading_settings_sheet_unsupported_light.png`
- [ ] `screenshots/azkar/reading_settings_sheet_unsupported_dark.png`

---

## Shared notification service integration

Azkar reminders are wired to the shared `NotificationService` defined in `docs/modules/services/notifications/spec.md`.

- [ ] Azkar reminders are built on the shared notification service instead of a feature-owned notification implementation.
- [ ] Azkar does not define its own permission, scheduling or presentation rules for notifications.
- [ ] The five-category reminder budget stays in this spec; the shared service enforces the app-wide total cap.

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

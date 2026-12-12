# Spec: Azkar reminders

> **Status:** In progress
> **Parent spec:** [Azkar & Tasbeeh spec](../spec.md)

Requirements below were moved verbatim from the parent spec (same text, same `[x]`/`[ ]` state). Part numbers refer to the original spec structure.

## Scope (Part 6)

- [ ] The user can add a reminder to any custom azkar category and to the four built-in daily categories: morning (`morning`), evening (`evening`), waking up (`waking_up`), and sleep (`sleep`); other built-in categories do not show the reminder option.
- [ ] The user can set the reminder time and choose which days it repeats.
- [ ] The user can edit or remove an existing reminder.
- [ ] An existing reminder can be removed from the permission or denied sheet even while notification permission is denied.
- [ ] Deleting an azkar category cancels all reminders attached to it.
- [ ] Restoring a built-in category keeps its reminder, because the category still exists after the restore.
- [ ] Saving a reminder stores it before scheduling its notification; a scheduling failure leaves no reminder without a schedule and no orphan notification (the previous reminder is restored or the new one is dropped and cancelled).
- [ ] Deleting a reminder removes its record before cancelling its notification, and a failed delete leaves the notification schedule untouched.

## Reminder form (Part 6)

- [ ] One row contains three sections: a centered, unboxed clock icon; a start-aligned column with the time label and selected time; and the time picker action.
- [ ] Save remains in the sheet header and is enabled only when the schedule is valid and differs from the values initially loaded.
- [ ] The weekday choices display four chips in the first row and three centered in the second row, ordered Saturday-first.
- [ ] All weekdays are selected by default for a new reminder, while editing preserves the saved selection.
- [ ] Permission and error content appears directly on the reminder sheet beneath its header, without an extra card.

## System behavior (Part 6)

- [ ] The app asks for notification and exact alarm permissions using the shared flow in `docs/modules/services/notifications/spec.md`.
- [ ] The reminder sheet keeps its title and close/back header visible while requesting notification permission, after permission is denied, and in error states.
- [ ] Reminders follow the shared scheduling and presentation rules in `docs/modules/services/notifications/spec.md`.
- [ ] At most five eligible azkar categories can have reminders, whether custom or from the four eligible built-in categories, chosen freely by the user.
- [ ] Each eligible category has at most one reminder schedule (one time across the selected weekdays).
- [ ] The user selects which days of the week a reminder repeats on (from Saturday to Friday; selecting all seven repeats every day).
- [ ] The app follows the battery-optimization guidance in `docs/modules/services/notifications/spec.md`.
- [ ] After notification permission is granted, the reminder sheet shows the battery-optimization guidance when the app is not exempt, and the exact-alarm guidance when exact alarms are unavailable on Android; each action requests the corresponding permission and rechecks.
- [ ] A failure while checking or requesting those permissions is shown to the user instead of being ignored.

## Shared notification service integration

Azkar reminders are wired to the shared `NotificationService` defined in `docs/modules/services/notifications/spec.md`.

- [ ] Azkar reminders are built on the shared notification service instead of a feature-owned notification implementation.
- [ ] Azkar does not define its own permission, scheduling or presentation rules for notifications.
- [ ] The five-category reminder budget stays in this spec; the shared service enforces the app-wide total cap.

## Out of scope (reminders topic)

No reminder-only out-of-scope items. The full list remains in [../spec.md](../spec.md).

## Quality assurance

Evidence types for this topic (see the parent spec for feature-wide QA status):

- Cubit/repository tests for eligibility, the five-category budget, and save/delete consistency; widget tests for each reminder-sheet state, including permission, denied, and error states.
- Integration coverage of the reminder create/edit/delete, denied-delete, and five-category-limit flows listed in the parent spec.
- Responsiveness across sizes, orientations, and text scale for the reminder sheet and time picker.
- Screenshots: delivered gallery rendered in [../README.md](../README.md) under Reminder (`screenshots/azkar/`). Not yet captured: `reminder_sheet_exact_alarm`, `reminder_sheet_permission_required`, `reminder_sheet_permission_denied`.

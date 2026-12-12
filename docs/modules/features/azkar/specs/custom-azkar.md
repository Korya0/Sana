# Spec: Custom azkar categories and zikr form

> **Status:** In progress
> **Parent spec:** [Azkar & Tasbeeh spec](../spec.md)

Requirements below were moved verbatim from the parent spec (same text, same `[x]`/`[ ]` state). Part numbers refer to the original spec structure.

## Custom azkar (Part 1)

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

## Custom azkar (Part 4 refinement)

> Part 4 requirements refine Parts 1–3. Where they conflict with an older line, Part 4 wins until the older line is reconciled.

- [x] The category name field is labeled "اسم قسم الأذكار".
- [x] The zikr text field keeps a fixed height and scrolls inside its box instead of growing with the content; no text field anywhere grows to fit its text.
- [x] The create action is a text+icon button in the body header (above the name field); there is no floating button.
- [x] Required fields show a red `*` mark, and optional fields show "(اختياري)".

## Custom azkar management (Part 5 confirmed behaviors)

- [x] The custom/modified azkar list avoids showing a loading skeleton for very fast loads to reduce visual flicker.

## Out of scope (custom-azkar topic)

Topic-scoped items carried from the parent spec; the full list remains in [../spec.md](../spec.md).

- Backup/export of custom azkar (cannot be done at this stage).

## Quality assurance

Evidence types for this topic (see the parent spec for feature-wide QA status):

- Cubit/repository and validator tests for create/edit/delete/restore and draft-preservation rules; widget tests for each form and list state, including validation errors and unsaved-changes dialogs.
- Integration coverage of the custom-category create/read and built-in edit/restore flows listed in the parent spec.
- Responsiveness across sizes, orientations, and text scale, including the full-screen zikr form and sheets.
- Screenshots: delivered gallery rendered in [../README.md](../README.md) under Forms & dialogs (`screenshots/azkar/`). Not yet captured: `edit_target_count_sheet`.

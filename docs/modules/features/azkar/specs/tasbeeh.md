# Spec: Tasbeeh counter

> **Status:** In progress
> **Parent spec:** [Azkar & Tasbeeh spec](../spec.md)

Requirements below were moved verbatim from the parent spec (same text, same `[x]`/`[ ]` state). Part numbers refer to the original spec structure.

## Tasbeeh card on the home screen (Part 2)

- [x] A full-width tasbeeh card appears above the azkar categories.
- [ ] When I have no saved tasbeeh items, the home card and tasbeeh screen share the same initial card: the title is "السبحة", the hint is "اختر ذكر", the three preset chips are shown, and "إنشاء سبحة" opens the custom-tasbeeh form.

## Tasbeeh screen (Part 2)

- [x] The tasbeeh has its own screen.
- [ ] When I have no saved tasbeeh items, the screen reuses the initial home tasbeeh card with the same title, hint, preset chips, and create action.
- [x] Below the app bar, the "قائمة السبح" action opens a sheet listing saved tasbeeh items; "إنشاء سبحة" opens the create form.
- [ ] The loaded screen itself does not scroll; long tasbeeh text scrolls only inside the reading card.
- [ ] The loaded screen reuses the reading card layout, with a copy chip, a centered text area, and the counter controls below; the tasbeeh entity has no virtue field, so it shows no virtue section.
- [ ] Edit and delete appear as icon-only actions inside the reading card.
- [ ] The app bar 3-dot icon opens the shared inline settings section (font size, haptics, volume-button counting).

## Counter (Part 2)

- [x] The tasbeeh text and counter appear together inside a card matching the reading-mode zikr card.
- [x] The zikr and counter are centered together in the available reading area; long text scrolls within that area.
- [x] The circular counter displays the remaining count when a target exists and shows completion at the target.
- [x] Tapping the circular counter increases the count.
- [x] After reaching a target, the next tap starts a new counting cycle at one.
- [x] I can count freely without a target.
- [x] A target count accepts at most four digits, and free counting stops at 9999.
- [ ] The circular counter, decrement control, and full-reset control appear together in an outlined pill beside the counting hint.

## Managing tasbeeh items (Part 2)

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

## Home (Part 4 refinement)

> Part 4 requirements refine Parts 1–3. Where they conflict with an older line, Part 4 wins until the older line is reconciled. These three lines are the saved/empty tasbeeh-card lines from the Part 4 Home group; the remaining Home lines are in [reading.md](reading.md).

- [x] The saved-tasbeeh card shows the zikr on up to two lines and no remaining-count line.
- [x] The saved-tasbeeh card does not show a remaining-count line (for example, "remaining 0 of 3").
- [x] When no tasbeeh is saved, the card is titled "السبحة" and its header action is the "إنشاء سبحة" text button with an add icon. *(Updated 2026-12-08; see D-031 and D-038 in [decisions.md](../decisions.md).)*

## Tasbeeh (Part 4 refinement)

- [x] Tasbeeh copy uses the "سبحة/سبح" wording everywhere; the selector field was removed in favour of "قائمة السبح".
- [x] The "إنشاء سبحة" action sits below the app bar with an add icon, beside "قائمة السبح".
- [x] The custom tasbeeh form's text field is labeled "نص السبحة".

## Tasbeeh (Part 5 confirmed behaviors)

- [x] When the tasbeeh screen opens while items are loading, it does not briefly show the empty preset/start state if saved items will be shown; the correct loaded state is shown once loading completes.
- [x] The tasbeeh item sheet allows me to edit or delete a shown saved tasbeeh item from the item list.

## Out of scope (tasbeeh topic)

No tasbeeh-only out-of-scope items. The full list remains in [../spec.md](../spec.md); the volume-button platform limits span the reader and tasbeeh screens, so they stay in the parent spec only.

## Quality assurance

Evidence types for this topic (see the parent spec for feature-wide QA status):

- Cubit/repository tests for counting, targets, persistence, and item management; widget tests for each tasbeeh screen and sheet state, including loading and empty states.
- Integration coverage of the preset-add/count/persist and counter-pill flows listed in the parent spec.
- Responsiveness across sizes, orientations, and text scale; gauge animation and reduced-motion behavior.
- Screenshots: delivered gallery rendered in [../README.md](../README.md) under Tasbeeh (`screenshots/azkar/`). Not yet captured: `tasbeeh_error` (plus `azkar_home_tasbeeh_card_error` if the card strip differs).

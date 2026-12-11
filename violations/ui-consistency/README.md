# UI consistency — phase 3

## Purpose

The app compared against itself, not against a rule. A finding here is a **preference inconsistency**: the same element, surface or job done two different ways in two places, or the same job taking more steps in one place than another. Nothing in this folder cites a rule id; the rule index in `../README.md` does not apply.

Every finding names the two places, says which one should win and why, and gives one recommendation. The recommendation is what makes the second place look like the first (or the better of the two), not a rewrite of both.

## Scope

Every screen, sheet, dialog and flow in `lib/features/**` and the `lib/core/widgets/**` they use, plus the `maktaba` feature being adopted (its views and sheets count even before it lands). `packages/` is out.

Phase 1 already covers code against the standards. This phase never re-files a rules violation; when a rule breach is also an inconsistency, it is named here only as the reason one side wins.

## Row format

| # | Severity | Place A | Place B | What differs | Why it matters | Which wins | Recommendation |
|---|---|---|---|---|---|---|---|

- `Severity`: `major`, `minor` or `nit`, per the key below. Every row carries it, and each file's summary table is a count of its own column.
- `Place A` and `Place B`: `path:line` for a control, surface or state, or, for a flow, the ordered steps written as `step -> step -> step` with the files that own them.
- `What differs`: the observable difference, not the implementation. "Two controls for one boolean" beats "Switch here, FilterChip there".
- `Why it matters`: what the user experiences, in one sentence.
- `Which wins` + `Recommendation`: the chosen side with its reason, then the concrete change that makes the other side match.

Ids are file-local: `UIC-CTL-001`, `UIC-SRF-001`, `UIC-FLW-001`, `UIC-STS-001`, `UIC-RHY-001`.

## Severity key

| Severity | Meaning |
|---|---|
| `major` | The user notices it as two different apps, or one path costs more steps to the same goal |
| `minor` | Visible but harmless: the user sees the drift and is not slowed by it |
| `nit` | Cosmetic drift: spacing, wording, label order |

## Files

| File | Covers |
|---|---|
| `controls.md` | Switches, steppers, sliders, selection controls, buttons, inputs: one control per job, one size and one interaction model per control |
| `surfaces.md` | Cards, list rows, section headers, app bars, sheets, dialogs: one surface identity per job, and the same content in the same container everywhere |
| `flows.md` | Step counts and order to reach the same goal, permission asking, setting edits: the shortest path wins and the others are brought to it |
| `states.md` | Loading, empty, error, offline, toasts and confirmations: one visual and one wording per state across features |
| `rhythm.md` | Spacing, gutters, section labels, text scale behaviour: the same rhythm on every screen and the same behaviour at large text |
| `motion.md` | Durations, curves, reduce-motion coverage, and the transitions themselves: content swaps, page pushes, overlays, skeletons, counting and completion motion |

## The pattern, with the worked example

The example is the permission flow, and it is here to define the pattern, not to be copied as a row.

In salawat, the notification permission and the battery-optimisation prompt arrive together in one sheet: one place, one decision, done. In the reminder (dhikr-repeat) flow the notification sheet comes first and the user can finish sending a reminder without ever improving the battery. Same goal, two step counts, and the second path leaves the reminder exposed to the delay the battery prompt exists to prevent.

That is what a `flows.md` finding looks like: the goal is "a reminder that will actually fire", salawat reaches it in one sheet, the reminder flow reaches it in one sheet plus a prompt that never appears, and the recommendation is to unify on salawat's single sheet.

The same pattern applies to a control built two ways (`controls.md`), a card used for one job here and a different card for the same job there (`surfaces.md`), two error treatments (`states.md`) and two rhythms on screens of the same rank (`rhythm.md`). Phase 3 generalises it by inspecting the app, not by restating this example, and it covers `maktaba` as it will sit against the rest.

## Results

89 rows, 6 files, separate from the 732 rules rows in `../README.md`.

| File | Ids | Rows | major | minor | nit | Covers |
|---|---|---|---|---|---|---|
| `controls.md` | `UIC-CTL-nnn` | 15 | 5 | 9 | 1 | Switches, steppers, sliders, selection controls, buttons, inputs, gestures |
| `surfaces.md` | `UIC-SRF-nnn` | 12 | 4 | 7 | 1 | Cards, list rows, section headers, app bars, sheets, dialogs |
| `flows.md` | `UIC-FLW-nnn` | 10 | 7 | 2 | 1 | Step counts and order, permission asking, setting edits, where an action lives |
| `states.md` | `UIC-STS-nnn` | 13 | 4 | 7 | 2 | Loading, empty, error, offline, toasts, confirmations |
| `rhythm.md` | `UIC-RHY-nnn` | 13 | 1 | 9 | 3 | Spacing, gutters, section labels, text scale behaviour, entry motion |
| `motion.md` | `UIC-MTN-nnn` | 26 | 3 | 20 | 3 | Durations, curves, reduce-motion coverage, the transitions themselves, motion that is missing and motion that runs where it should not |
| **total** | | **89** | **24** | **54** | **11** | 6 files |

Four rows also describe a defect phase 1 has filed (`UIC-SRF-002`, `UIC-SRF-006`, `UIC-STS-001`, `UIC-RHY-002`). Each names its phase-1 id and carries the phase-1 severity; fix the defect once, against the phase-1 row. `UIC-SRF-001` was the fifth such pair, but its phase-1 copy (`CORE-OVS-030`) was folded into this row in pass 3, so the row here is now the only record of it.

The shipped app pins the text scale to 1.0 at `lib/sana_app.dart:67`, so phase 3 records no large-text comparison. The phase-1 rows on scale behaviour rest on tests that raise the scale rather than on anything this folder can observe.

## Method

1. Build the inventory of screens, sheets, dialogs and flows from the router and the views.
2. For each job (a boolean setting, a list row, a confirmation, a permission, a save), collect every place it is done.
3. Keep only the jobs done more than one way; one row per job, naming the two places.
4. Decide the winner by the rule of the shorter path and the more-used surface, and record the reason.
5. No code changes. This folder is the only thing written.

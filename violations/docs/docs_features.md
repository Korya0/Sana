# docs features violations

- Owner: `tests-docs-config`
- Scope: `docs/modules/features/**` (azkar, qibla, quran, salawat_repeat: README, spec, decisions, status, local_library_maintenance)
- Size: 11 files, 1,739 lines
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 4 |
| minor | 14 |
| nit | 4 |
| doc | 0 |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| DFT-001 | `docs/modules/features/azkar/spec.md:13` | `DOC-SPEC-2` | major | Part 1 alone holds 33 requirements across five screens (7 home, 10 reading, 13 custom, 1 copying, 2 font size), and the spec runs to 7 Parts plus a shared-notification section with roughly 100 requirements; the rule allows about 8 to 15 per Part and a split past 4 Parts or 60 requirements | Split Azkar into separate specs (azkar reading, custom azkar, tasbeeh, reminders) and keep each Part at 8 to 15 lines |
| DFT-002 | `docs/modules/features/azkar/spec.md:246` | `DOC-SHOTS` | major | The "Screenshots (expected)" block lists 138 paths (`screenshots/azkar/home_tasbeeh_initial_light.png`, `reader_loading_light.png`, `custom_form_create_light.png` and so on) that do not exist; the delivered gallery in `screenshots/azkar/` uses a different state vocabulary (`azkar_home_default`, `zikr_list_loading`, `custom_azkar_form_create_empty`), so the inventory documents a set nobody took | Delete the inventory and point at the gallery the README already renders, or re-list only the frames that are genuinely missing |
| DFT-003 | `docs/modules/features/azkar/spec.md:222` | `DOC-TRUTH` | minor | The approved evidence line states "120 source files / 132 test files / 0 files without tests; 584 unit and widget tests passing; 97.36% line coverage"; the repository now has 138 files under `lib/features/azkar` and 108 azkar test files, so the numbers no longer describe the code they certify | Re-measure and restate, or drop the numbers and keep the approval date |
| DFT-004 | `docs/modules/features/azkar/decisions.md:165` | `DOC-DEC` | minor | The decision ids jump from D-026 to D-028 and from D-032 to D-034; D-027 and D-033 do not exist anywhere in the file, so two decisions were deleted rather than marked superseded | Restore the two entries as superseded stubs, or record where they went |
| DFT-005 | `docs/modules/features/azkar/decisions.md:216` | `DOC-DEC` | minor | Four entries use a status outside the allowed vocabulary ("In progress; widget tests pass, awaiting visual verification" at D-035, D-037, D-038, D-039) and fourteen more use "Confirmed", which is not one of Active, Unconfirmed or Superseded | Map them onto Active, Unconfirmed or Superseded and keep the verification note in the body |
| DFT-006 | `docs/modules/features/azkar/README.md:96` | `DOC-LAYOUT` | nit | The feature keeps its decisions in a second file (`decisions.md`, 246 lines) while the README is 163 lines; the rule allows the split only past about 300 lines | Move the decisions back into the README until it approaches 300 lines |
| DFT-007 | `docs/modules/features/azkar/README.md:27` | `DOC-README` | nit | The README carries two Mermaid diagrams (the layer diagram and a second decision-flow diagram); the section is specified as one diagram | Fold the second diagram into prose or into the first |
| DFT-008 | `docs/modules/features/salawat_repeat/README.md:177` | `DOC-TRUTH` | minor | Four decisions supersede `spec.md` by line number (lines 17 and 50 at D-012, 15, 43 and 45 at D-013, 38 at D-016, 34 at D-017); after the 2026-12-11 realignment those lines hold different text (17 is "Android only", 50 is the boot receiver), so the cross-references point at nothing | Reference the requirement text instead of line numbers, or re-anchor them |
| DFT-009 | `docs/modules/features/salawat_repeat/spec.md:1` | `DOC-SPEC-4` | minor | The spec header has no `**Created:**` date and the file has no Open Questions section, both of which the spec template and the documentation standard call for | Add the created date and an Open Questions section (or state that none are open) |
| DFT-010 | `docs/modules/features/qibla/spec.md:75` | `DOC-SPEC-5` | major | `[x]` claims "A full integration test suite covers the complete Qibla feature flows", and the header (line 5) reports "11 integration tests passing", while `integration_test/` does not exist in the repository and the feature README says so | Reopen the item as `[ ]` and keep the historical count in the revision note, not as current evidence |
| DFT-011 | `docs/modules/features/qibla/spec.md:100` | `DOC-SHOTS` | minor | The spec says "Existing captures are `.jpg`" and lists 34 expected paths under per-state subfolders (`screenshots/qibla/qibla_compass/facing_light.png`); every delivered file is a flat `.png` (`qibla_compass_facing_light.png`) and none of the subfolders exist | Point at the delivered naming and drop the `.jpg` claim |
| DFT-012 | `docs/modules/features/qibla/spec.md:51` | `DOC-PRINC` | minor | The spec says that in night mode "the compass markings and center details are white in the normal state"; the painter resolves ticks from theme tokens (`activeColor`/`neutralColor` blended with `AppConstants.opacityDisabled`), which in dark mode is the brand gold, and the feature README describes dimmed brand ticks | Correct the spec to the token behaviour |
| DFT-013 | `docs/modules/features/qibla/README.md:143` | `DOC-PRINC` | minor | D-009 states the message card's padding is `AppSize.p20`; `message_card.dart:130` pads `start: p24`, `end/top/bottom: p16` | State the actual padding values |
| DFT-014 | `docs/modules/features/qibla/README.md:157` | `DOC-DEC` | minor | D-011 is still "Unconfirmed" and describes `integration_test/qibla_harness.dart` as the chosen mechanism, while the Tech Debt list (line 176) says the file no longer exists; the decision is left standing for an artefact that is gone | Mark D-011 superseded by the integration-suite removal, or restate it as a plan |
| DFT-015 | `docs/modules/features/qibla/README.md:121` | `DOC-DEC` | nit | The decisions are out of order: D-013 sits between D-006 and D-007 | Reorder the entries or add a note that D-013 was added later |
| DFT-016 | `docs/modules/features/qibla/spec.md:3` | `DOC-LIFE` | minor | The spec status is "Production (confirmed 2026-11-28)" while the README status is "In development", reopened 2026-12-07; the lifecycle rule pairs a live spec with an `In development` README | Set one status for the pair and keep the reopening history in a note |
| DFT-017 | `docs/modules/features/quran/spec.md:44` | `DOC-SPEC-5` | major | `[x]` claims a full integration suite, naming `integration_test/quran_flow_test.dart`; the file does not exist and the note directly under it says so, but the box stays checked | Uncheck it and keep the journeys in the proposed list below |
| DFT-018 | `docs/modules/features/quran/spec.md:48` | `DOC-SHOTS` | minor | `[x]` says screenshots are "organized under `screenshots/quran/{reader,index,tasmee}/`" and line 60 says the closure files are `.jpeg`; the gallery is flat `.png` files (`screenshots/quran/reader_ready_light.png`) and no such subfolders exist; 26 expected paths are missing | Restate what was delivered and delete the 26 stale paths |
| DFT-019 | `docs/modules/features/quran/README.md:10` | `DOC-README` | minor | Sources of Truth lists seven files; the rule allows 3 to 6 | Drop the least load-bearing entry (the microphone service is a dependency, not a source of the reader) |
| DFT-020 | `docs/modules/features/quran/spec.md:18` | `DOC-PRINC` | minor | The spec labels the home action «ابدأ قراءة» while `AppStrings.quranStartReading` is «ابدأ القراءة» (`app_strings.dart:23`), and the integration list at line 54 names a shortcut «البحث» that is not one of the four home actions | Use the shipped strings verbatim |
| DFT-021 | `docs/modules/features/quran/spec.md:13` | `DOC-SPEC-2` | minor | The single Requirements Part holds 19 requirement lines, over the 8 to 15 band, and the file numbers its QA section "Part 2" with no Part 1 | Split the requirements by screen and number the Parts consistently |
| DFT-022 | `docs/modules/features/quran/README.md:4` | `DOC-README` | nit | The status line reads "In development (developer decision 2026-12-07; closed 2026-11-30 by developer confirmation)", which is two statuses in one field | Keep the current status in the header and move the closure history to a note |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `docs/modules/features/azkar/README.md:74` | `DOC-PRINC` | The storage description was checked against `versioned_list_store.dart`, `tasbeeh_item_model.dart` and `azkar_constants.dart`: the `{version, items}` envelope, the unreadable-backup key, the 1-9999 clamps and the `-1 - index` fallback id all exist as described |
| `docs/modules/features/azkar/README.md:67` | `DOC-PRINC` | The route table matches `app_routes.dart:9-14` exactly (`/azkar/:categoryKey`, `/zikr-form`, `/custom-zikr-form`, `/custom-azkar-list`, `/tasbeeh`) |
| `docs/modules/features/azkar/README.md:68` | `DOC-PRINC` | `maxCategoriesWithReminder = 5` and the four eligible built-in ids (`morning`, `evening`, `waking_up`, `sleep`) match `azkar_reminder_constants.dart:6-19` |
| `docs/modules/features/azkar/README.md:75` | `DOC-PRINC` | The reading-settings defaults (font size 20 clamped 14-32) match `azkar_tasbeeh_settings_entity.dart:23-37` |
| `docs/modules/features/qibla/README.md:27` | `DOC-PRINC` | The glossary's 6 degree facing tolerance matches `AppConstants.qiblaFacingTolerance = 6` |
| `docs/modules/features/qibla/README.md:186` | `DOC-SHOTS` | The qibla gallery names match the delivered files and every referenced image exists |
| `docs/modules/features/salawat_repeat/README.md:87` | `DOC-PRINC` | D-009 says the screen carries no brand override and reads the app tokens; `salawat_repeat_window_section.dart:188` fills the chosen row from `colors.primary`, and no palette or theme override file exists under the feature |
| `docs/modules/features/salawat_repeat/spec.md:4` | `DOC-SPEC-5` | The spec deliberately marks nothing `[x]` and says the developer verifies in the running app, which is the honest reading of the rule |
| `docs/modules/features/quran/README.md:39` | `DOC-PRINC` | The reader-initialization description matches `quran_cubit.dart`: one initialize per open, no app loading UI, retry resets and re-runs, nothing emitted after close |
| `docs/modules/features/quran/local_library_maintenance.md:1` | `DOC-PRINC` | The file lists the local patches to `packages/quran_library`; `packages/` is out of audit scope, so the claims were not verified and are not counted as violations |
| `docs/modules/features/salawat_repeat/status.md:1` | `DOC-LIFE` | A session handoff file is allowed to exist while a spec is open |

## Notes for the next auditor

- The recurring pattern in this scope is a spec that was written ahead of the work and never reconciled with what shipped: `[x]` on integration tests that do not exist (DFT-010, DFT-017), screenshot inventories for frames nobody took (DFT-002, DFT-011, DFT-018), and evidence numbers from an earlier tree (DFT-003).
- The feature READMEs are in much better shape than the specs: their behaviour claims held up against the code in every spot checked, and their galleries all resolve.
- Azkar's `decisions.md` is the only feature decision log with numbering gaps and free-text statuses; the other three keep decisions inside the README in the documented format.

# agents playbook violations

- Owner: audit lead (post-review coverage)
- Scope: `.agents/` — 9 standards (691 lines), 9 skills (36 files, 1,646 lines) and `AGENTS.md` (56 lines), reviewed against the code they govern
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Why this file exists: the phase 1 audit reviewed the code against the standards but never the standards against the code, so a stale rule and a code breach were indistinguishable. Every row here is a rule that the code contradicts, judged with the code as the source of truth.

Second pass (2026-12-11): an independent reviewer's delta was verified against the code and applied. Added `PB-012` to `PB-015`; corrected `PB-004`'s fix and its lint count (pass 3 folded `PB-004` into `CFG-001`).

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 1 |
| minor | 1 |
| nit | 1 |
| doc | 9 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| PB-001 | `.agents/standards/architecture.md:6-28` | `ARCH-FOLD` | doc | The fixed structure block names `lib/app.dart`; the repo has `lib/sana_app.dart`, and `project.md` records no override for the rename. The same block also lists `l10n/ gen-l10n ARB files and output`, a second path this repo does not have (no `lib/l10n/`, and `project.md:89` overrides l10n to `AppStrings`) | Rename the file in the structure block, or add an override to `project.md` |
| PB-005 | `.agents/standards/project.md:44-50` | `PROJ-DEP` | doc | The dependency list omits `device_preview` and `flutter_localizations`, both in `pubspec.yaml`, so the "in use" list cannot be trusted as the record | Add both with their reason |
| PB-006 | `.agents/standards/project.md:19` | `PROJ-DEC` | doc | The HTTP client row reads "n.a. — no remote API layer", and it is already wrong today: `dio` is in the resolved tree, `pubspec.lock:212` marks it transitive through `packages/quran_library/pubspec.yaml:17`. The maktaba merge adds four more remote sources on top, and the same coupling `PLT-018` files for `audio_service` applies | Update it in the merge's step 0 |
| PB-007 | `.agents/standards/architecture.md:74` | `ARCH-ERR` | major | The rule says a state carries "the failure or a code, not final user text". Every feature in the repo carries a localized message on the failure and renders it, which is why the audit produced seven `major` rows and one dismissal for the same architecture choice | The code is the source of truth: amend the rule to allow a message on the failure and a mapped string in the state, and delete the seven contradicting rows' premise |
| PB-010 | `AGENTS.md:12` | `AGENTS-DOD` | nit | The definition of done requires "changelog updated"; the repo has no changelog file, so the item can never be satisfied | Drop it, or name the file the changelog lives in |
| PB-011 | `.agents/standards/documentation.md:10-25` | `DOC-LAYOUT` | doc | The layout gives every shared core service a docs folder under `docs/modules/services/`; three exist and five services (`clipboard`, `firebase`, `local_storage`, `microphone`, `volume_buttons`) have none | Keep the rule; the five missing folders are the open work `docs/backlog.md` tracks |
| PB-012 | `.agents/standards/project.md:4` | `PROJ-DEC` | doc | The "Fixed for every project (do not ask)" line still requires "gen-l10n from the start", while line 89 of the same file overrides l10n to `AppStrings` with no ARB; an agent reading the file top-down is told to do the opposite of what the project does | Drop gen-l10n from line 4 and point at the override list |
| PB-013 | `.agents/standards/project.md:26` | `DOC-TRUTH` | doc | The row "Optional widget test for no-needless-scroll — yes — Every scroll screen/state is tested" is not true of the code: `SettingsView`'s `CustomScrollView` has no scroll assertion (`TST-002`), and the qibla 600-wide case and the custom azkar list are incomplete (`TST-003`, `TST-004`) | Narrow the reason to the screens that are covered, or drop the claim and let the test rows carry the state |
| PB-014 | `.agents/standards/code-style.md:8-27` | `STYLE-TOOL` | doc | The prescribed `analysis_options.yaml` writes `linter: rules:` as a YAML sequence of bare rule names; the analyzer requires a map of rule to bool there, so the block cannot be copied verbatim and every row that says "adopt the prescribed block" (`CFG-001`) would leave an invalid analysis options file | Rewrite the snippet with `rules:` as a map (`always_declare_return_types: true`, and so on) |
| PB-015 | `.agents/skills/build-and-release/references/release-checklist.md:12-17` | `PROJ-ENV` | doc | All three build commands carry `--flavor <flavor> --dart-define-from-file=config/<flavor>.json`, and the IPA line assumes a macOS/Xcode target, while `project.md:39` records "Flavors: none (single applicationId)" and `project.md:10` records iOS as not shipped; the skill's own rule 4 (`SKILL.md:27`) says "when flavors are used", so the checklist contradicts the skill it belongs to | Give the plain commands and add the flavor and dart-define variants as an "if the project has flavors" note |
| PB-016 | `.agents/skills/testing/assets/test-plan.md:3` | `DOC-LAYOUT` | minor | The test-plan template every feature plan is copied from opens with `Spec: docs/specs/<feature>/spec.md`, but specs live at `docs/modules/features/<feature>/spec.md` (`documentation.md:12-19`, and every real spec: `docs/modules/features/azkar/spec.md`) and there is no `docs/specs/`. Every generated plan starts with a dead path | Change the line to `docs/modules/features/<feature>/spec.md`. This also narrows the file's Dismissed row "`.agents/skills/**` ... none names a mechanism the project lacks", which `PB-015` already contradicts |
| PB-017 | `.agents/standards/project.md:88-97` | `PROJ-DEC` | doc | The override list records nine overrides and no secure-storage one, while `AGENTS.md:42` ("Tokens go in secure storage") and `data-and-integration.md:21` (`flutter_secure_storage` for tokens and PII) both require it and the repo has no secure storage and no auth. `project.md:3` says every override carries a reason, and `violations/README.md:23` ground rule 2 already asserts a "no secure storage (no auth)" override that does not exist in the file, so reviewers are told to trust an override they cannot find | Add the override line with its reason (no accounts, no tokens), or delete "no secure storage" from `violations/README.md:23` |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `.agents/standards/ui.md:84` | `UI-L10N` | Mandates gen-l10n/ARB, but `project.md:89` overrides it to `AppStrings` and the override is applied everywhere. The base text reads as absolute but the override mechanism is the project's own design |
| `.agents/standards/ui.md:16-30` | `UI-1`…`UI-15` | All fifteen token rules are followed by the theme layer and enforced by the audit; the breaches are in features, not in the rule |
| `AGENTS.md:14-33` | `AGENTS-DOD` | Every skill in the load table exists with its `SKILL.md` |
| `.agents/standards/project.md:99-105` | `PROJ-GOT-1`…`6` | All six gotchas match real code: RTL row order, `max(h48, minTapTarget)`, no const `AppSize`, `shp`/`stp`/`sbp` gutters, `Expanded` in rows, no controllers in `build()` |
| `.agents/standards/performance.md` | `PERF-1`…`15` | No rule contradicts the code; every breach found is filed against the feature that has it |
| `.agents/skills/**` (except the checklist) | `AGENTS-DOD` | The nine skills describe process, not code shape, and none names a mechanism the project lacks |

## Notes for the next auditor

- `.agents/` is the source of every rule id in this folder. When a row here changes, the rule index in `violations/README.md` must be updated in the same commit.
- PB-007 is the one row in the whole audit that settles an architecture question rather than a file: seven `major` rows across the feature files (and one dismissal in `features/salawat_repeat.md`) describe the same choice. Applying PB-007 means those seven rows become one doc fix, not seven code changes.
- The three skills that carry code-shape rules (review checklist, test patterns, coding/integration) are the only ones worth re-reading when the standards change.

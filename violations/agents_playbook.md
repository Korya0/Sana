# agents playbook violations

- Owner: audit lead (post-review coverage)
- Scope: `.agents/` — 9 standards (691 lines), 9 skills (36 files, 1,646 lines) and `AGENTS.md` (56 lines), reviewed against the code they govern
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Why this file exists: the phase 1 audit reviewed the code against the standards but never the standards against the code, so a stale rule and a code breach were indistinguishable. Every row here is a rule that the code contradicts, judged with the code as the source of truth.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 1 |
| minor | 3 |
| nit | 3 |
| doc | 4 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| PB-001 | `.agents/standards/architecture.md:6-28` | `ARCH-FOLD` | doc | The fixed structure block names `lib/app.dart`; the repo has `lib/sana_app.dart`, and `project.md` records no override for the rename | Rename the file in the structure block, or add an override to `project.md` |
| PB-002 | `.agents/standards/testing.md:4,32` | `TEST-CMD` | minor | The standard requires integration tests for critical journeys and gives `flutter test integration_test`; the repo has no `integration_test/` directory, so the command fails and no journey is covered | Either rebuild the suite (`docs/backlog.md` already tracks it) or state in the standard that the suite is suspended |
| PB-003 | `.agents/standards/git-and-workflow.md:32` | `GIT-ENFORCE` | minor | "Run format, analyze, and tests in a git pre-commit hook and in CI" — `core.hooksPath` is `/dev/null` and there is no `.github/`, so nothing enforces it | Add a hook script and a CI workflow, or record the decision not to |
| PB-004 | `.agents/standards/code-style.md:6-28` | `STYLE-TOOL` | minor | The prescribed analyzer block sets `strict-casts`, `strict-inference` and `strict-raw-types` and six lints; `analysis_options.yaml` sets none of the three and four of the six, so the standard describes a gate the project does not run | Adopt the prescribed block, or amend the standard to the lints the project actually uses |
| PB-005 | `.agents/standards/project.md:44-50` | `PROJ-DEP` | nit | The dependency list omits `device_preview` and `flutter_localizations`, both in `pubspec.yaml`, so the "in use" list cannot be trusted as the record | Add both with their reason |
| PB-006 | `.agents/standards/project.md:19` | `PROJ-DEC` | doc | The HTTP client row reads "n.a. — no remote API layer"; the maktaba merge adds dio and four remote sources, so the row is about to be wrong | Update it in the merge's step 0 |
| PB-007 | `.agents/standards/architecture.md:74` | `ARCH-ERR` | major | The rule says a state carries "the failure or a code, not final user text". Every feature in the repo carries a localized message on the failure and renders it, which is why the audit produced seven `major` rows and one dismissal for the same architecture choice | The code is the source of truth: amend the rule to allow a message on the failure and a mapped string in the state, and delete the seven contradicting rows' premise |
| PB-008 | `.agents/skills/code-review/references/review-checklist.md:15` | `CR-UI` | doc | The checklist requires "user-facing strings in `gen-l10n`"; the project overrides l10n to `AppStrings` (`project.md:89`) and has no ARB files, so the checklist contradicts the project it reviews | Make the checklist defer to `project.md` overrides instead of naming the base mechanism |
| PB-009 | `.agents/standards/testing.md:15` | `TEST-2` | nit | Names `mocktail` and `bloc_test`; neither is a dependency and `bloc_test` is not used anywhere in 194 test files | Name the pattern (fake first, mock only when a fake is impractical) without naming packages the project does not carry |
| PB-010 | `AGENTS.md:12` | `AGENTS-DOD` | nit | The definition of done requires "changelog updated"; the repo has no changelog file, so the item can never be satisfied | Drop it, or name the file the changelog lives in |
| PB-011 | `.agents/standards/documentation.md:10-25` | `DOC-LAYOUT` | doc | The layout gives every shared core service a docs folder under `docs/modules/services/`; three exist and five services (`clipboard`, `firebase`, `local_storage`, `microphone`, `volume_buttons`) have none | Keep the rule; the five missing folders are the open work `docs/backlog.md` tracks |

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

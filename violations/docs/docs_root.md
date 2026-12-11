# docs root violations

- Owner: `tests-docs-config`
- Scope: `docs/decisions.md`, `docs/backlog.md`, `docs/modules/README.md`, `docs/_templates/spec.md`, `docs/_templates/feature_readme.md`
- Size: 5 files, 145 lines
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 1 |
| minor | 1 |
| nit | 1 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| DRO-001 | `docs/decisions.md:1` | `DATA-PKG-5` | major | The project decision log holds two entries (playbook migration, salawat render values) and no package decision, while `pubspec.yaml` carries about a dozen added packages (go_router, flutter_bloc, get_it, get, hive_flutter, firebase_core, geolocator, sensors_plus, permission_handler, flutter_local_notifications, timezone, flutter_timezone, flutter_svg, solar_icons_flutter, flutter_islamic_icons, skeletonizer, toastification, flutter_animate, device_preview, quran_library). `data-and-integration.md:57` and `documentation.md:52` require package additions to be logged here | Log one decision per package (or one grouped decision) with the reason it was chosen and what was rejected. `FB-004`, `LST-007`, `LOC-011` and `NTF-033` all folded here: the same empty decision log, one package at a time. `FB-004` also carried that `docs/backlog.md:11` still says the crash service is undecided |
| DRO-004 | `docs/backlog.md:3` | `DOC-TRUTH` | minor | The backlog still carries "inventory every screen state and capture a documentation screenshot per state before the next merge", while every feature spec marks "capture screenshots for every screen and state" as `[x]`; the two statements cannot both describe the current state | Replace the blanket item with what is actually outstanding (the azkar README's "not captured yet" list and the tasmee/microphone frames) |
| DRO-006 | `docs/_templates/spec.md:1`, `docs/_templates/feature_readme.md:1` | `DOC-PRINC` | nit | Both templates have drifted from the files they generate: every shipped spec carries a `**Revised:**` history line and a Note, and every shipped README carries Testing and Verification sections, while neither template has them | Bring the templates up to the shape the real specs and READMEs use |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `docs/decisions.md:14` | `DOC-DEC` | D-002 was checked against the code: `AppSize.icon12`, `AppSize.icon20` and the `primary`/`textOnPrimary` row fill all exist, and the entry already records that `surfaceBrandMuted` was removed, so it is current rather than stale |
| `docs/backlog.md:6` | `DOC-TRUTH` | The integration-test item matches the repository: `integration_test/` is absent (recorded once in `tests/conventions.md` TST-010) |
| `docs/backlog.md:9` | `DOC-TRUTH` | The logging item matches the code: no `print` or `debugPrint` remains in `lib/`, so the open item is a real gap, not a stale note |
| `docs/modules/README.md:25` | `DOC-LAYOUT` | The "not documented yet" list matches `lib/core/services/`: clipboard, firebase, local_storage, microphone and volume_buttons have no README, while app_icon, location and notifications do |
| `docs/_templates/spec.md:28` | `DOC-SPEC-7` | The template does end with a Quality assurance Part, as the rule requires |
| `README.md` | `DOC-*` | The root README is judged in `config/config.md`, per the auditor brief, not here |
| `docs/decisions.md:5` | `DOC-DEC` | D-001 records the migration from `docs/rules/`; that folder is gone and `.agents/standards/` is in place, so the decision describes the repository correctly |

## Notes for the next auditor

- The two structural gaps here (DRO-001, DRO-002) are the same gap from two angles: the project log has never been used for packages or architecture overrides, only for the playbook migration and one visual deviation.
- Feature-scoped decisions live in the feature READMEs and `docs/modules/features/azkar/decisions.md`, which `documentation.md:52` allows; the project log is for project-wide choices only.
- `docs/backlog.md` is the only place the missing integration suite is tracked; the per-feature specs contradict it (see `docs/docs_features.md` DFT-010 and DFT-017).

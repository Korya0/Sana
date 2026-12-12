# Violations — audit index

Three phases, three kinds of finding. This folder holds all of them.

| Phase | Kind | What it measures | Status |
|---|---|---|---|
| 1 | Rules audit | The code against `.agents/standards/*`, `AGENTS.md` and the skills | done (29 files, 732 rows, 2 blockers) |
| 2 | maktaba adoption | `maktaba_plan.md` — single source of truth (audit rows + execution plan): the feature brought into our tree file by file under the current rules, not a branch merge | done (unified plan; execution awaits developer Gate 1) |
| 3 | UI consistency | The app against itself: the same job done two different ways | done — 89 rows in `ui-consistency/` (see its README) |

Whole folder: 36 finding files, 855 rows — phase 1 732, phase 2 34, phase 3 89 — with 2 blockers, both in phase 1. Counted from the rows in the files, not carried over.

Base commit for every line reference: `375022d33446b48446f8790e369be9b108782761` (branch `final/refactor`, cut from `rebuild/develop`). Cite `path:line` from that commit.

## Scope

In scope: `lib/`, `test/`, `docs/`, `screenshots/`, `assets/`, `android/`, `web/`, the repo root files, and `.agents/`.
Out of scope: `packages/` (vendored `quran_library`). For `lib/features/quran`, judge only the boundary with the package: wrapping, imports, types leaking through the domain contract. Never audit package internals.

## Ground rules every auditor follows

1. **The code is the source of truth.** Where a rule or a doc states something the code does not do, that is a **doc violation**: recommend deleting or fixing the doc. Never recommend changing code to match a doc.
2. **`project.md` overrides beat the base standards text.** AppStrings instead of gen-l10n/ARB, no secure storage (no auth), scaled `AppSize`, slivers only, portrait lock. Never flag code for following an override (`PROJ-OVR-*`).
3. `lib/sana_app.dart` vs `lib/app.dart`, and `project.md`'s dependency list missing `device_preview`/`flutter_localizations`: **doc violations**.
4. Generic skill text naming `mocktail`, `bloc_test`, `dio`, `drift`, `gen-l10n`: **not violations**.
5. `test/` not mirroring `lib/` by path: map by subject. Flag a test only when it has no counterpart subject at all.
6. Missing `integration_test/`: documented tech debt in `docs/backlog.md`. Record it once (in `tests/conventions.md`), never per feature.
7. `analysis_options.yaml` missing `strict-*` and 4 lints, and the absence of CI and hooks: **real violations**, recorded once in `config/config.md`.
8. **Responsive, never adaptive.** The question is always "can this overflow at some width from the smallest phone to tablet", never "does it look bad on a tablet".
9. **No code changes anywhere.** The `violations/` folder is the only thing written. Each auditor writes only its own file(s).
10. Auditors do not commit and do not push. Finished files go to main; main commits once at the end.

## Severity key

| Severity | Meaning |
|---|---|
| `blocker` | Wrong behaviour, a shipped bug, a secret exposed, or a rule breach that makes the rest of the file unreviewable |
| `major` | Clear rule breach with visible or structural cost |
| `minor` | Clear rule breach with small local cost |
| `nit` | Style-level deviation, no behaviour impact |
| `doc` | The code is right; the doc or rule is wrong |

## Row format

One row per violation. `#` is a file-local id: file prefix + counter (`AZK-DD-001`).

Every row is bilingual. The `Violation` and `Fix` cells carry an Arabic sentence first, then a plain `<br>`, then the original English sentence unchanged. The Dismissed tables and the `Notes for the next auditor` bullets follow the same shape, and so does the one-line scope sentence in each file's header.

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| AZK-DD-001 | `lib/features/azkar/data/repositories/x.dart:42` | `ARCH-ERR` | major | بيرجّع exception خام من غير `Result` عند الحدود<br>Returns a raw exception; no `Result` at the boundary | حوّله لـ `FailureResult` وسجّل مرة واحدة عند الـ catch site<br>Convert to `FailureResult` and log once at the catch site |

Rules for rows:
- One row per violation. When the same rule repeats mechanically across many locations in the same file's scope (e.g. a raw string in 40 widgets), write **one** row: list up to five locations, then `+N more` and the count.
- Both halves say the same thing: the Arabic is written for the developer reading his own audit, the English is the original text and stays byte-identical. A language pass never rewords, adds or drops a finding.
- IDs, file paths, code identifiers, widget and package names stay in English inside both halves.
- Cite the narrowest rule id. Two ids are allowed when two rules genuinely bite (`UI-1, PROJ-GOT-2`).
- The `Fix` column is a recommendation, never a patch. No code blocks.
- Every file ends with a **Dismissed** table (checked, not a violation, with why) and a **Summary** count table at the top.
- A finding that belongs to another file's scope: mention it in that file's `Notes for the next auditor`, do not list it as a violation.

## File ownership

| Auditor | Files |
|---|---|
| azkar-data-domain | `features/azkar_data_domain.md` |
| azkar-cubits-views | `features/azkar_cubits.md`, `features/azkar_views.md` |
| azkar-widgets-a | `features/azkar_widgets_azkar.md` |
| azkar-widgets-b | `features/azkar_widgets_tasbeeh.md` |
| qibla-quran | `features/qibla.md`, `features/quran.md` |
| salawat-repeat | `features/salawat_repeat.md` |
| core-widgets | `core/widgets_overlays_states.md`, `core/widgets_controls.md` |
| core-services | `services/*.md` (all 8) |
| core-foundation | `core/theme_constants.md`, `core/utils_foundation.md`, `core/router_di.md` |
| tests-docs-config | `tests/conventions.md`, `docs/docs_root.md`, `docs/docs_features.md`, `docs/docs_services.md`, `config/config.md`, `config/platform.md`, `config/assets.md` |

## Results

### Phase 1 — the rules audit of this repo

29 files, 732 rows. Two blockers.

| File | Owner | Rows | blocker | major | minor | nit | doc |
|---|---|---|---|---|---|---|---|
| `agents_playbook.md` | audit lead (playbook) | 12 | 0 | 1 | 1 | 1 | 9 |
| `config/assets.md` | tests-docs-config | 2 | 0 | 0 | 1 | 1 | 0 |
| `config/config.md` | tests-docs-config | 14 | 0 | 3 | 3 | 4 | 4 |
| `config/platform.md` | tests-docs-config | 17 | 1 | 6 | 5 | 5 | 0 |
| `core/router_di.md` | core-foundation | 22 | 0 | 3 | 14 | 5 | 0 |
| `core/theme_constants.md` | core-foundation | 22 | 0 | 0 | 13 | 9 | 0 |
| `core/utils_foundation.md` | core-foundation | 31 | 0 | 6 | 13 | 12 | 0 |
| `core/widgets_controls.md` | core-widgets | 41 | 0 | 7 | 24 | 10 | 0 |
| `core/widgets_overlays_states.md` | core-widgets | 52 | 0 | 7 | 22 | 20 | 3 |
| `docs/docs_features.md` | tests-docs-config | 45 | 0 | 4 | 16 | 5 | 20 |
| `docs/docs_root.md` | tests-docs-config | 3 | 0 | 1 | 1 | 1 | 0 |
| `docs/docs_services.md` | tests-docs-config | 22 | 0 | 5 | 9 | 1 | 7 |
| `features/azkar_cubits.md` | azkar-cubits-views | 26 | 1 | 5 | 12 | 8 | 0 |
| `features/azkar_data_domain.md` | azkar-data-domain | 44 | 0 | 6 | 23 | 15 | 0 |
| `features/azkar_views.md` | azkar-cubits-views | 14 | 0 | 4 | 5 | 5 | 0 |
| `features/azkar_widgets_azkar.md` | azkar-widgets-a | 133 | 0 | 21 | 71 | 41 | 0 |
| `features/azkar_widgets_tasbeeh.md` | azkar-widgets-b | 42 | 0 | 5 | 20 | 17 | 0 |
| `features/qibla.md` | qibla-quran | 46 | 0 | 8 | 32 | 6 | 0 |
| `features/quran.md` | qibla-quran | 38 | 0 | 11 | 19 | 8 | 0 |
| `features/salawat_repeat.md` | salawat-repeat | 35 | 0 | 5 | 20 | 10 | 0 |
| `services/app_icon.md` | core-services | 7 | 0 | 0 | 3 | 4 | 0 |
| `services/clipboard.md` | core-services | 3 | 0 | 0 | 3 | 0 | 0 |
| `services/firebase.md` | core-services | 3 | 0 | 1 | 1 | 1 | 0 |
| `services/local_storage.md` | core-services | 5 | 0 | 0 | 4 | 1 | 0 |
| `services/location.md` | core-services | 8 | 0 | 1 | 4 | 3 | 0 |
| `services/microphone.md` | core-services | 6 | 0 | 0 | 4 | 2 | 0 |
| `services/notifications.md` | core-services | 18 | 0 | 0 | 12 | 6 | 0 |
| `services/volume_buttons.md` | core-services | 8 | 0 | 0 | 5 | 3 | 0 |
| `tests/conventions.md` | tests-docs-config | 13 | 0 | 0 | 11 | 2 | 0 |
| **total** | | **732** | **2** | **110** | **371** | **206** | **43** |

### Phase 2 — maktaba adoption

Unified 2026-12-12 into the single source of truth `features/maktaba_plan.md` (the 34 audit rows live in its appendix, mapped to execution phases). The feature audit for the branch being adopted, in the same format. No blocker remains: `MKT-001` was regraded to `major` in the second pass, because the data source does set its send and receive timeouts; what is left of it is an unmanaged `Dio` client beside the shared one the plan adds.

| File | Owner | Rows | blocker | major | minor | nit | doc |
|---|---|---|---|---|---|---|---|
| `features/maktaba_plan.md` | audit lead (phase 2) | 34 | 0 | 12 | 17 | 3 | 2 |
| **total** | | **34** | **0** | **12** | **17** | **3** | **2** |

### Blockers

1. `config/platform.md` `PLT-001`: the Google Services Gradle plugin is applied (`android/app/build.gradle.kts:8`) and declared (`android/settings.gradle.kts:23`), but no `google-services.json` exists in the repo and `.gitignore:59` ignores it, so a clean clone cannot build the Firebase path.
2. `features/azkar_cubits.md` `AZK-CB-024`: saving an edit to a built-in category always fails. `takenNames` drops the category's own entry from the custom list (`:118`) and then adds every built-in title wholesale (`:122-128`), so the category's own name is in the set and `:129-133` returns `categoryNameDuplicate`; the view's copy of the same rule disagrees, because `_loadExistingNames` removes the current name first (`:125`), and no test saves a built-in override.

- Withdrawn: `MIC-001` (microphone, `RECORD_AUDIO`). `packages/quran_library/android/src/main/AndroidManifest.xml:9` declares the permission and the package is a path dependency with an Android plugin, so the manifest merger grants it and the mic flow works. The row is removed and the fact is recorded in `services/microphone.md` under Dismissed.

### What to fix first

Ordered by what would hurt a user or a build. From the observer's shortlist, deduplicated.

1. `PLT-001` — the Android build cannot run on a clean clone (missing `google-services.json`, gitignored).
2. `AZK-CB-024`: saving an edit to a built-in category always fails with a duplicate-name error, so the only edit the app offers there (delete a zikr, change a target count) never lands.
3. `AZK-WT-002` — the azkar home screen can push content past the viewport on a `NeverScrollableScrollPhysics` view, and its own test asserts the overflow as a pass.
4. `CORE-OVS-009` — `AppStateView`'s screen variant pads `p24` where every other screen uses `shp`, so five screens are 8 px out.
5. `CORE-OVS-007` — `AppStateHeader` caps title and message at two lines, so long errors are cut on every failure path.
6. `SLW-RP-001` / `CORE-OVS-025` — the salawat app bar floats and scrolling hides the only save action while a draft is dirty; fix the core default, which closes both.
7. `SLW-RP-003`: `load()` and `rearm()` both drop the `Result` from `resync()`, so a failed native re-arm still shows the reminder as on, and `rearm()` runs on every resume.
8. `PLT-012` — the Kotlin scheduler falls back to `salawat_nabi_1` while the app default is `salawat_nabi_4`.
9. `UTL-007` — `AppLogger.error`/`warning` hard-code `report: true`, so expected denials become crash reports once a sink is wired.
10. `CFG-001` — no `strict-*` and four missing lints; every auditor worked around it by hand.
11. `PLT-006`, `PLT-007` — the web target's splash points at a file that does not exist and two manifest icons 404.
12. `PB-007` — settle the one architecture question: `Failure` carrying user text. Applying PB-007 turns seven `major` rows into one doc fix.
13. `AZK-CB-006` (now `minor`): `applyCategoryUpdate` accepts an empty list, emits a loaded state with zero items, divides by zero, and a list widget indexes into it. The second pass found no live path, because a built-in zikr cannot be deleted, so it is a defensive guard rather than a bug.

## Phase 3: `ui-consistency/`

Phase 3 is not a rules audit. **The rule index below does not apply there**: a finding cites consistency, not a rule id. It compares the app against itself and records preference inconsistencies, each with a recommendation:

- the same element built two different ways in two places;
- a card or component used in one place and not in an equivalent place, or a different card for the same job;
- the same task taking more steps in one place than another, with a proposed single flow.

The reference pattern is the permission flow: in salawat the notification permission and the battery-optimisation prompt arrive together in one sheet; in the dhikr-repeat reminder flow the notification sheet comes first and you can finish sending a reminder without ever improving the battery, so the two are split. That is an example of the pattern, not an entry to copy: phase 3 generalises it and finds every instance across the app by inspecting it, and it covers the maktaba2 feature as it will sit against the rest of the app. Files are added under `violations/ui-consistency/` in phase 3, one per comparison area.

## Rule index

Short, stable ids. `source:line` is where the rule lives.

### `AGENTS.md`
| Id | Source | Rule |
|---|---|---|
| `AGENTS-CMD` | AGENTS.md:5 | Format, analyze (zero warnings), test |
| `AGENTS-DOD` | AGENTS.md:11 | Definition of done |
| `AGENTS-1` | AGENTS.md:36 | `FooView` never `FooScreen`; no logic/HTTP/storage/raw numbers/raw strings in widgets |
| `AGENTS-2` | AGENTS.md:37 | No cross-feature imports; `core/` imports no feature except `di/` and `router/` |
| `AGENTS-3` | AGENTS.md:38 | One GetIt container; resolve only in `core/di/`, route builders, `BlocProvider.create` |
| `AGENTS-4` | AGENTS.md:39 | `isClosed` before `emit` after `await`; cubits never call cubits |
| `AGENTS-5` | AGENTS.md:40 | Directional geometry; no `SafeArea` around scrollables; `AppScrollBehavior` |
| `AGENTS-6` | AGENTS.md:41 | `AppPressable` for taps, `AppToast` for toasts, no `SnackBar`; edge-to-edge and unfocus at root |
| `AGENTS-7` | AGENTS.md:42 | No secrets or tokens in code, assets or logs |
| `AGENTS-8` | AGENTS.md:43 | Verify a package on pub.dev before adding it |
| `AGENTS-9` | AGENTS.md:44 | Never weaken/skip/delete a test; a bug fix starts with a failing regression test |
| `AGENTS-10` | AGENTS.md:45 | Do not hand-edit generated files |
| `AGENTS-11` | AGENTS.md:46 | Stop and update the spec when scope grows |
| `AGENTS-12` | AGENTS.md:47 | Ask when a decision is missing from `project.md` |
| `AGENTS-13` | AGENTS.md:48 | Never mark a spec `[x]` or write Goal/Out of Scope/Open Questions |
| `AGENTS-BND` | AGENTS.md:51 | Boundaries: allowed / ask first / never |

### `project.md`
| Id | Source | Rule |
|---|---|---|
| `PROJ-ID` | project.md:8 | Identity: platforms, min OS, Dart pin, Arabic-only RTL |
| `PROJ-DEC` | project.md:15 | Per-project decisions (Firebase, no HTTP layer, manual JSON, Hive, themes, fonts, routes) |
| `PROJ-TOK` | project.md:28 | Design token values (seed colors, spacing/radius, breakpoints, Figma deviations) |
| `PROJ-DEP` | project.md:44 | Dependency list (see ground rule 3) |
| `PROJ-ENV` | project.md:52 | No flavors, Shorebird OTA |
| `PROJ-TERM` | project.md:55 | Terminology: Zikr, Azkar, Tasbeeh, Qibla, Quran; never "Adhkar" |
| `PROJ-COPY` | project.md:59 | Copy rules: Fusha, ASCII `.`, `؟` only in dialog questions, `«»`, never `!` or `…`, no dead strings |
| `PROJ-DATA` | project.md:63 | `{version, items}` envelope, failure types, pinned keys |
| `PROJ-WIDGETS` | project.md:67 | Core widget inventory — check before building; re-implementing is a violation |
| `PROJ-OVERLAY` | project.md:77 | Overlay identity owners (one owner per overlay type) |
| `PROJ-OVR-1` | project.md:89 | l10n → `AppStrings`, Arabic only, no ARB |
| `PROJ-OVR-2` | project.md:90 | `AppSize` scaled getters, not const |
| `PROJ-OVR-3` | project.md:91 | Text scale pinned at 1.0 |
| `PROJ-OVR-4` | project.md:92 | `AppSliverList`/`AppSliverGrid` only; `ListView`/`GridView` forbidden |
| `PROJ-OVR-5` | project.md:93 | Portrait locked; breakpoints defined, no breakpoint layout |
| `PROJ-OVR-6` | project.md:94 | Feature-shared widgets in `features/<f>/presentation/widgets/common/` |
| `PROJ-OVR-7` | project.md:95 | `app_fonts_family.dart`, `context.shouldReduceMotion` naming |
| `PROJ-OVR-8` | project.md:96 | `AppTextField` forces RTL; numeric rows force LTR |
| `PROJ-OVR-9` | project.md:97 | Native form controls keep their own tap handling |
| `PROJ-GOT-1` | project.md:100 | RTL row order mirrors Figma |
| `PROJ-GOT-2` | project.md:101 | `max(AppSize.h48, AppConstants.minTapTarget)` for tap targets |
| `PROJ-GOT-3` | project.md:102 | No `AppSize` in const defaults or const widgets |
| `PROJ-GOT-4` | project.md:103 | Screen gutter is `shp`/`stp`/`sbp`, never a raw `p16` |
| `PROJ-GOT-5` | project.md:104 | `Text` in a `Row` needs `Expanded`/`Flexible` |
| `PROJ-GOT-6` | project.md:105 | No controllers or focus nodes in `build()` |

### `architecture.md`
| Id | Source | Rule |
|---|---|---|
| `ARCH-FOLD` | architecture.md:6 | Fixed folder structure |
| `ARCH-DIR` | architecture.md:30 | Dependency direction; domain pure Dart; no cross-feature imports |
| `ARCH-DOMAIN` | architecture.md:35 | Domain layer optional, decided per feature and recorded |
| `ARCH-CUBIT` | architecture.md:41 | Cubit/Bloc: sealed states, `isClosed`, ownership, scoping, no context, no cross-cubit |
| `ARCH-DI-1` | architecture.md:59 | One container, wiring in `app_injector.dart` |
| `ARCH-DI-2` | architecture.md:60 | `setup<Feature>Dependencies` past ~4 registrations |
| `ARCH-DI-3` | architecture.md:61 | Lifetimes: services/repos lazy singleton, cubits factory |
| `ARCH-DI-4` | architecture.md:62 | Constructor injection; `sl<T>()` only at the three allowed sites |
| `ARCH-DI-5` | architecture.md:63 | Fixed startup order; tests reset the container |
| `ARCH-ROUTER` | architecture.md:65 | go_router: constants, typed args, per-feature routers, shell tabs, redirects |
| `ARCH-ERR` | architecture.md:72 | `Result<T>`, sealed `Failure`, boundary conversion, no raw exceptions |
| `ARCH-ENV` | architecture.md:77 | No scattered `kDebugMode` forks in business logic |
| `ARCH-CHECK` | architecture.md:80 | New-feature checklist |

### `code-style.md`
| Id | Source | Rule |
|---|---|---|
| `STYLE-TOOL` | code-style.md:6 | Prescribed `analysis_options.yaml`, zero warnings, no deprecated APIs |
| `STYLE-NAME` | code-style.md:35 | The naming table (View, Widget, Cubit, State, Entity, VO, Model, Repo, DataSource, UseCase, Service, Platform, Store, Capability, Client, Failure, Args, DI fn, constants, service constants, theme extension, dialog, skeleton, flow, section, card) |
| `STYLE-NAME-REST` | code-style.md:61 | Contracts, static-only tiers, storage keys, callbacks, extensions, enum ownership, route holder, JSON keys, MethodChannel, `AppStrings` keys, id prefixes, duration tokens, `Result` reserved, collisions, test doubles, `ValueKey` |
| `STYLE-IMPORT` | code-style.md:78 | Import order; no `lib/src` cross-package imports |
| `STYLE-KEYS` | code-style.md:81 | No raw string literal as a key; named constant from first use |
| `STYLE-ORG` | code-style.md:86 | 2+ uses go to `core/`; extensions follow their layer |
| `STYLE-COMMENT` | code-style.md:90 | Comments say why; no banners; `///` on public data/domain; `TODO(name)` only |
| `STYLE-SIZE` | code-style.md:101 | Function ~40, `build()` ~80, file ~300; `final`; no `!` without proof; no `dynamic` |
| `STYLE-LOG` | code-style.md:105 | One logger at the data boundary; `AppLogger` only; no PII; `report:` flag; tags |
| `STYLE-ASYNC` | code-style.md:117 | Every Future awaited or `unawaited`; double-fire guard; `mounted`/`isClosed`; cancel in dispose |
| `STYLE-MODERN` | code-style.md:123 | Records, patterns, sealed switches, enhanced enums, persisted enum keys |
| `STYLE-GEN` | code-style.md:126 | Never hand-edit generated code |
| `STYLE-PKG` | code-style.md:129 | Wrap a third-party package behind our own interface when it spreads |

### `ui.md`
| Id | Source | Rule |
|---|---|---|
| `UI-1` | ui.md:16 | No raw `Color`/`Colors.*`/font sizes/magic paddings/`Icons.x` in widgets |
| `UI-2` | ui.md:17 | `ThemeExtension` for 2+ themes; never branch on `context.isDark` in widgets |
| `UI-3` | ui.md:18 | Every M3 slot mapped; `NoSplash`; usage comment above each color |
| `UI-4` | ui.md:19 | Value-named const tokens; never named by use |
| `UI-5` | ui.md:20 | Light and dark exist from the first view |
| `UI-6` | ui.md:21 | Off-scale Figma value → nearest token + `docs/decisions.md` |
| `UI-7` | ui.md:22 | `Color(0x…)` only in palette files; `withValues(alpha:)` with `AppConstants.opacity*`; painters take resolved colors |
| `UI-8` | ui.md:23 | Error roles split; non-obvious slots mapped explicitly |
| `UI-9` | ui.md:24 | Overlay surfaces resolved inside the builder |
| `UI-10` | ui.md:25 | A new theme color touches every `AppColors` location |
| `UI-11` | ui.md:26 | Scaled size tokens never const; resolve in `build()`, never cache |
| `UI-12` | ui.md:27 | `AppGap` vs `SizedBox`; spacing vs dimension tokens |
| `UI-13` | ui.md:28 | Padding classified by what it touches (`shp`/`stp`/`p*`) |
| `UI-14` | ui.md:29 | Value-named vs role-named families, never mixed |
| `UI-15` | ui.md:30 | `AppConstants`/`AppValidators`/`ContextExtensions` ownership |
| `UI-WIDGETS` | ui.md:32 | Widget classes not `_buildX`; all view states; skeletons from the real tree; `AppStateView`; sheet/dialog anatomy; no `part`/`export` |
| `UI-SHEET` | ui.md:40 | Sheet anatomy and `AppSheetBody` scroll ceiling |
| `UI-DIALOG` | ui.md:41 | Dialog anatomy and action order |
| `UI-OVERFLOW` | ui.md:47 | Overflow table (`maxLines`, `Expanded`, `textScalerOf`) |
| `UI-LAYOUT` | ui.md:57 | Space-driven layout, no fixed heights, fitting content must not scroll |
| `UI-EDGE` | ui.md:59 | Edge-to-edge once at root; no per-screen overlay styles |
| `UI-SAFE` | ui.md:60 | No `SafeArea` around scrollables; `SliverSafeArea`/`MediaQuery.paddingOf` |
| `UI-TEXT` | ui.md:77 | Respect text scale; styles from `AppTextStyles`; no `.copyWith` on app styles |
| `UI-L10N` | ui.md:83 | l10n and RTL (as overridden by `PROJ-OVR-1`) |
| `UI-A11Y` | ui.md:92 | 48dp targets, 4.5:1 contrast, `AppPressable` only, one semantic node, reduce-motion |
| `UI-FORMS` | ui.md:101 | Form/validator rules, root `unfocus`, disable submit while pending |
| `UI-ANIM` | ui.md:104 | Implicit first, dispose controllers, tokens, reduce-motion |
| `UI-OVERLAY` | ui.md:109 | `AppToast` not `SnackBar`; `BlocListener` + `listenWhen`; one owner per overlay type |
| `UI-TOAST` | ui.md:114 | Toast contract |
| `UI-FIDELITY` | ui.md:117 | Fidelity check and deviation log |

### `data-and-integration.md`
| Id | Source | Rule |
|---|---|---|
| `DATA-LAYER` | data-and-integration.md:8 | Data source vs repository; repositories never depend on each other |
| `DATA-HTTP` | data-and-integration.md:14 | HTTP client, timeouts, auth, cancellation, retries (n.a. here: no HTTP layer) |
| `DATA-AUTH` | data-and-integration.md:20 | Tokens/PII in secure storage only; no secrets in source or assets |
| `DATA-STORAGE` | data-and-integration.md:27 | Local storage choice, keys, migrations, UTC, off-thread |
| `DATA-OFFLINE` | data-and-integration.md:31 | Offline strategy declared per data type |
| `DATA-RT` | data-and-integration.md:34 | Typed streams, backoff, close on dispose |
| `DATA-FIREBASE` | data-and-integration.md:37 | Firebase through services; initializer; off in debug |
| `DATA-PERM` | data-and-integration.md:40 | Permission rationale, denied and permanently denied, manifest declarations |
| `DATA-PLATFORM` | data-and-integration.md:45 | Platform channels, Pigeon, `*Platform` wrappers, native approval |
| `DATA-DEEPLINK` | data-and-integration.md:48 | Deep links parsed and validated in the router |
| `DATA-PKG-1` | data-and-integration.md:53 | Package exists on pub.dev |
| `DATA-PKG-2` | data-and-integration.md:54 | Package maintained |
| `DATA-PKG-3` | data-and-integration.md:55 | License and publisher acceptable |
| `DATA-PKG-4` | data-and-integration.md:56 | Not replaceable by a few lines |
| `DATA-PKG-5` | data-and-integration.md:57 | Recorded in `docs/decisions.md` |
| `DATA-TIME` | data-and-integration.md:60 | Store UTC, format at render |

### `testing.md` (+ `skills/testing/references/test-patterns.md`)
| Id | Source | Rule |
|---|---|---|
| `TEST-WHAT` | testing.md:6 | Unit / widget / integration targets; no goldens |
| `TEST-1` | testing.md:14 | Behaviour, not implementation details |
| `TEST-2` | testing.md:15 | Hand-written fakes over mocks |
| `TEST-3` | testing.md:16 | Deterministic: no network, no real clock, no sleeps |
| `TEST-4` | testing.md:17 | `test/` mirrors `lib/`; one group per class; behaviour names; AAA |
| `TEST-5` | testing.md:18 | A bug fix starts with a failing regression test |
| `TEST-6` | testing.md:19 | Never weaken, skip or delete a test |
| `TEST-7` | testing.md:20 | Accessibility guidelines in widget tests |
| `TEST-8` | testing.md:21 | Reset GetIt between tests |
| `TEST-SCROLL` | testing.md:23 | `expectNoExtraScroll`, four viewports, positive tall-content case |
| `TEST-CMD` | testing.md:30 | Test commands |
| `TEST-REPORT` | testing.md:34 | Report exactly what ran; never claim untested |
| `TEST-PLAN` | testing.md:37 | Per-feature test plan from acceptance criteria |
| `TEST-MANUAL` | testing.md:40 | Manual device checklist |
| `TEST-PAT-LAYOUT` | test-patterns.md:5 | Harness naming, group and test naming |
| `TEST-PAT-UNIT` | test-patterns.md:11 | Unit test targets per layer |
| `TEST-PAT-WIDGET` | test-patterns.md:16 | Widget wrapper, locales, all states, `pump()` for loading |
| `TEST-PAT-GETIT` | test-patterns.md:26 | GetIt isolation; never real storage/HTTP/Firebase |

### `performance.md`
| Id | Source | Rule |
|---|---|---|
| `PERF-1` | performance.md:7 | Const constructors and const widgets |
| `PERF-2` | performance.md:8 | No expensive work in `build()` |
| `PERF-3` | performance.md:9 | Keep `build()` small |
| `PERF-4` | performance.md:10 | Narrow rebuilds (`buildWhen`, `BlocSelector`) |
| `PERF-5` | performance.md:11 | Widget classes over helper methods |
| `PERF-6` | performance.md:12 | Lazy lists; stable keys for reordering items |
| `PERF-7` | performance.md:13 | No intrinsics in lists and grids |
| `PERF-8` | performance.md:14 | Minimize `saveLayer` triggers |
| `PERF-9` | performance.md:15 | Dispose everything created |
| `PERF-10` | performance.md:16 | Heavy work off the UI isolate |
| `PERF-11` | performance.md:17 | Sized image assets, `cacheWidth`/`cacheHeight` |
| `PERF-12` | performance.md:18 | Light `main()`, defer init past the first frame |
| `PERF-13` | performance.md:19 | No polling timers where a scheduler exists |
| `PERF-14` | performance.md:20 | Do not hold context, lists or images past the view |
| `PERF-15` | performance.md:21 | App size |
| `PERF-MEASURE` | performance.md:25 | Measurement workflow (process, not code review) |
| `PERF-CHECK` | performance.md:32 | Review checklist |

### `documentation.md`
| Id | Source | Rule |
|---|---|---|
| `DOC-PRINC` | documentation.md:7 | Code is the source of truth; write what code cannot tell; no file lists, no empty sections |
| `DOC-LAYOUT` | documentation.md:10 | Docs tree layout and file roles |
| `DOC-LIFE` | documentation.md:27 | Spec → README lifecycle; docs updated in the same task |
| `DOC-SPEC-1` | documentation.md:33 | Requirement lines are user-visible and testable |
| `DOC-SPEC-2` | documentation.md:34 | 8–15 requirements per Part; split past 4 Parts or 60 |
| `DOC-SPEC-3` | documentation.md:35 | Out of Scope is mandatory, with reasons |
| `DOC-SPEC-4` | documentation.md:36 | Goal/Out of Scope/Open Questions come from the developer |
| `DOC-SPEC-5` | documentation.md:37 | `[x]` only when verified in the running app |
| `DOC-SPEC-6` | documentation.md:38 | Mid-development edits stay visible |
| `DOC-SPEC-7` | documentation.md:39 | Every spec ends with a Quality assurance Part |
| `DOC-SPEC-8` | documentation.md:40 | Partly built feature handling |
| `DOC-SPEC-9` | documentation.md:41 | Requirements from other sources converted, provenance noted |
| `DOC-README` | documentation.md:43 | Feature README sections, header, size |
| `DOC-DEC` | documentation.md:46 | Decision format; never deleted, superseded |
| `DOC-TRUTH` | documentation.md:54 | `[Inferred]`/`Unconfirmed` tagging; real dates |
| `DOC-SHOTS` | documentation.md:57 | Screenshot naming and freshness |
| `DOC-CHECK` | documentation.md:60 | Finishing checklist |

### `git-and-workflow.md`
| Id | Source | Rule |
|---|---|---|
| `GIT-PATH` | git-and-workflow.md:6 | Which path a change takes |
| `GIT-BRANCH` | git-and-workflow.md:16 | Branch naming; never commit to `main` |
| `GIT-COMMIT` | git-and-workflow.md:19 | Conventional commits; one logical change; never secrets |
| `GIT-PR` | git-and-workflow.md:26 | PR contents |
| `GIT-HANDOFF` | git-and-workflow.md:29 | `status.md` handoff every session |
| `GIT-ENFORCE` | git-and-workflow.md:32 | Format/analyze/tests in a pre-commit hook and CI |

### `skills/code-review/references/review-checklist.md`
| Id | Source | Rule |
|---|---|---|
| `CR-ARCH` | review-checklist.md:6 | Architecture and code checklist (boundaries, `sl<T>()`, `Result`, `copyWith`, naming and keys) |
| `CR-UI` | review-checklist.md:13 | UI, l10n, a11y, resources checklist |
| `CR-SENS` | review-checklist.md:19 | High-sensitivity gate (auth, payments, permissions, user data) |

### `docs/decisions.md`
| Id | Source | Rule |
|---|---|---|
| `DEC-D001` | docs/decisions.md:3 | The `.agents/` playbook supersedes the old `docs/rules/` |
| `DEC-D002` | docs/decisions.md:8 | Approved off-scale values and token mapping for the salawat screen — do not flag as raw numbers |

## Known distorter

`flutter analyze` does not enforce `strict-casts`/`strict-inference`/`strict-raw-types`, nor `always_declare_return_types`, `avoid_dynamic_calls`, `directives_ordering`, `unawaited_futures`. Grep for those manually; a clean analyze proves nothing about them. Recorded once in `config/config.md`.

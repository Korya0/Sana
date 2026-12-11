# Observer report on the phase 1 rules audit

> **Superseded.** This is a pre-pass-2 snapshot: it describes the tree at `a35d159` (28 files, 719 rows), and the row ids it quotes have since been removed, merged or corrected (`MIC-001`, `AZK-W-112`, `CORE-CTL-029`, `QIB-DOC-001/004/007`, `QUR-DOC-002/003/004`, `NTF-020/023/024/025`, `LOC-021/022`, `FB-005`, and `GIT-ENHANCE`, which `config/platform.md:10` and `:69` record as corrected to `PLT-002` and withdrawn as `PLT-015`). Read it as the history of that pass, not as a current id list; `violations/README.md` is the live index.

- Reviewer: independent observer over the ten-auditor pass
- Repo: `Korya0/Sana`, branch `final/refactor`, head `a35d159`
- Line-reference base: `375022d` (confirmed: `git diff 375022d a35d159` adds only `violations/`, so every cited line still resolves)
- Scope reviewed: `violations/README.md` and all 28 violation files

## Verdict

The audit is thorough and its evidence is mostly real, but it is not ready to act on as written. Fix it before anyone codes against it.

What holds up: all 28 summary tables sum correctly (719 rows: 2 blocker, 120 major, 356 minor, 192 nit, 49 doc); the path and rule-id citations are almost all valid (one invented rule id in 719 rows, two shorthand filenames); and the rows I opened in `services/`, `config/`, `core/`, `tests/` and `docs/` cite accurate lines. The auditors clearly read the code.

What does not hold up:

1. One of the two blockers is false. `MIC-001` claims `RECORD_AUDIO` can never be granted. It is declared in `packages/quran_library/android/src/main/AndroidManifest.xml:9`, and `quran_library` is a path dependency (`pubspec.yaml:62-63`) with an Android plugin, so the manifest merger adds it to the app. The microphone flow works. Acting on `MIC-001` would mean "fixing" a working permission.
2. One major row overstates its case. `PLT-007` says all four capitalised icon names in `web/manifest.json` 404. Two of them do (`Icon-192.png` and `Icon-512.png` are absent, only lowercase copies exist), but `Icon-maskable-192.png` and `Icon-maskable-512.png` exist exactly as cited. Half the row's evidence is wrong, so keep the row and correct it rather than acting on its fix list.
3. 38 of the 49 `doc` rows sit in feature and service files, while the ownership table gives `docs/` to `tests-docs-config`, and that auditor grades the same class of stale-spec defect as major or minor in its own file. One severity key means two different things depending on who filed the row. Twelve doc defects are filed twice, with different severities.
4. Roughly a dozen defects are filed two to four times, and in three cases one auditor files as a violation exactly what another auditor dismissed as correct.
5. The native Kotlin layer (717 lines, 6 files) has zero rows, and `.agents/` (36 files, in scope) has no owner at all.

## How I checked

Read the index and all 28 files. Then, for each file, opened at least five cited `path:line` locations and compared the source to the row's claim (about 150 rows opened in total). Ran two mechanical sweeps: every `path:line` citation in every file against the real tree, and every rule id in the `Rule` column against the index. Confirmed the load-bearing facts independently: the merged manifest, the Gradle plugins and signing block, `web/manifest.json` against `web/icons/`, `pubspec.yaml` constraints, `NotificationBudget`, `res/raw`, `analysis_options.yaml`, the `test/` counts, tracked-file status, and the reader/caller counts for every row that claims dead code.

## 1. Coverage

Covered properly: every folder under `lib/` (all 324 files map to an owner), all 194 test files, `docs/`, `screenshots/`, `assets/`, `android/`, `web/`, and the seven root config files. I could not find a `lib/` or `test/` file that no auditor touched.

Gaps, in order of how much they cost:

| Area | Files | Owner | Gap |
|---|---|---|---|
| `.agents/` | 36 | nobody | In scope per the README, assigned to nobody. Nine standards and nine skills (27 files counting references and assets). Three standards collected piecemeal doc rows (`project.md` in `config.md`, `firebase.md`, `widgets_controls.md`; `ui.md` in `widgets_overlays_states.md`); `architecture.md`, `code-style.md`, `testing.md`, `performance.md`, `documentation.md`, `git-and-workflow.md` and `data-and-integration.md` were never reviewed against the code, and no skill file was read at all. The one invalid rule id (`GIT-ENHANCE`) and the one wrong rule source (`code-style.md:84`) both survive because of this. |
| `android/**.kt` | 6 files, 717 lines | `config/platform.md` says "5 Kotlin files" in scope | Zero rows on any Kotlin file. There are six, not five. `MainActivity.kt` (84 lines) owns the volume-key interception and three channel registrations; `SalawatRepeatScheduler.kt` is 461 lines. I checked the salawat channel by hand (all five Dart methods have a handler, so no defect there), but nobody else did. |
| `flutter_launcher_icons_dark.yaml`, `flutter_launcher_icons_light.yaml` | 2 | root config, `config/config.md` | Mentioned in no file at all. `pubspec.lock` likewise. |
| `MainActivity.dispatchKeyEvent` | 1 | `config/platform.md` or `services/volume_buttons.md` | `volume_buttons.md` dismissed `onPause` only. The interception itself (`return true` for both volume keys while enabled, app-wide) has no row. Arguably correct as designed, but it is a user-visible behaviour change with no reviewer. |

Also worth saying: `.agents/standards/*` is where every rule id comes from. An audit that reviews the code against the standards but never the standards against the code cannot tell a stale rule from a breach. That is exactly the failure `CORE-OVS-041` found in `ui.md` and nobody generalised.

## 2. Rows I dispute

### Wrong finding, not just a bad line number

| Row | File | Claim | What the code says |
|---|---|---|---|
| `MIC-001` | `services/microphone.md` | blocker: `RECORD_AUDIO` is absent, so the permission can never be granted on Android | `RECORD_AUDIO` is declared in `packages/quran_library/android/src/main/AndroidManifest.xml:9`. `quran_library` is a path dependency with an Android plugin, so the library manifest merges into the app manifest and the permission is granted. Downgrade to minor: the app's own manifest does not declare a permission it depends on, which is a fragility, not a broken flow. |

Partly right, worth keeping but not as written:

- `PLT-007`: `web/manifest.json` does list `icons/Icon-192.png` and `icons/Icon-512.png`, and those files do not exist (`web/icons/` holds lowercase `icon-192.png`, `icon-512.png`, `icon-192-maskable.png`, `icon-512-maskable.png`). So two icons 404 on case-sensitive hosting and installability suffers. But the two maskable entries resolve: `Icon-maskable-192.png` and `Icon-maskable-512.png` are present with that exact capitalisation. Rewrite the row to name the two files that are actually missing, and do not tell the developer to lowercase all four.

### Right finding, unusable citation

`features/azkar_views.md` mis-cites line numbers in `custom_azkar_form_view.dart` in four of the five rows that touch it. The file is 393 lines:

| Row | Cited | Actual |
|---|---|---|
| `AZK-VW-002` | `:258-259` | `_loadExistingNames` and both `sl<...UseCase>()()` calls are at `:107-109` |
| `AZK-VW-004` | `:186` | the `zikr_form_view.dart` import is at `:36` |
| `AZK-VW-007` | `:529-533` | the childless `SliverPadding` is at `:379-383` (the `zikr_form_view.dart:243-247` half of the row is correct) |
| `AZK-VW-011` | `:411-543` | past EOF, in a row that itself states the file is 393 lines |

All four defects are real at the true lines. The citations have to be corrected or the file cannot be used.

### Rule id that does not exist

`PLT-002` cites `GIT-ENHANCE`. The index id is `GIT-ENFORCE`. Only invalid id in the set; the finding itself (release signs with the debug keystore, `build.gradle.kts:54`) is correct.

### Rule ids that do not apply

| Row | Cited | Why it does not fit |
|---|---|---|
| `QUR-PRES-005` | `UI-2` ("never branch on `context.isDark`") | The code does not branch, it pins `isDark: false` (`quran_view.dart:173`). The defect is real (light banner in dark mode) but `UI-5` is the rule. |
| `NTF-012` | `UI-2` | A service reading the palettes is not a widget branch. `UI-10` or `DATA-LAYER` fit. |
| `AZK-DD-031` | `UI-15`, plus `code-style.md:84` as source | `UI-15` is constant-holder ownership; the row is about raw numbers in a domain entity. The cited source line is not where that rule lives (`STYLE-ORG` is `code-style.md:86`). |
| `CORE-OVS-050` | `AGENTS-2` | The rule governs `lib/` layering. The row is a core test importing a feature test harness, which is a real smell but not this rule. |
| `AZK-W-047`, `AZK-W-075` | `PROJ-OVR-9` | Legitimate enforcement (the code defeats the override with `AbsorbPointer` over a `Switch`), but the two rows are one defect in two near-identical widgets and the whole-row tap target may be a deliberate accessibility choice. Merge them and ask the developer rather than prescribing "let the switch handle its own tap". |

### Severity calls that are off

- `NTF-003` is graded `doc` while its own text says the stated minimum SDK cannot compile the file. Either the constraint is the wrong doc (then say so and keep `doc`), or it is a build break (major). Pick one.
- `AZK-VW-005` and `AZK-WT-002` are the same defect (the home screen's content exceeds the viewport on a `NeverScrollableScrollPhysics` scroll view). Both are graded major, which is right, but they read as two findings and should be one.
- `SLW-RP-001` (major, floating app bar hides the save action) and `CORE-OVS-025` (minor, the same default) are one defect with two severities.

## 3. Consistency

### The same defect filed by two auditors with two severities

| Defect | Rows | Grades |
|---|---|---|
| Notifications README says `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` is not declared (it is, `AndroidManifest.xml:18`) | `DSV-004`, `NTF-023` | major, doc |
| Notifications README says two state views have no consumer (they do, `azkar_reminder_form_bottom_sheet.dart:218,227`, `salawat_repeat_permission_bottom_sheet.dart:128,136`) | `DSV-009`, `NTF-024` | minor, doc |
| Notifications README tells consumers to pass `ownerLimit`, which does not exist in `lib/` | `DSV-003`, `NTF-020` | minor, doc |
| Notifications spec `[x]` claims an integration suite that does not exist | `DSV-006`, `NTF-025` | major, doc |
| Location spec `[x]` integration suite | `DSV-012`, `LOC-022` | major, doc |
| Location spec `[x]` full file coverage | `DSV-013`, `LOC-021` | minor, doc |
| Qibla spec `[x]` integration suite | `QIB-DOC-004`, `DFT-010` | doc, major |
| Qibla D-009 padding (`message_card.dart:130-135` is `p24`/`p16`, the doc says `p20`) | `QIB-DOC-001`, `DFT-013` | doc, minor |
| Qibla spec vs README status | `QIB-DOC-007`, `DFT-016` | doc, minor |
| Quran README Sources of Truth count | `QUR-DOC-002`, `DFT-019` | doc, minor |
| Quran spec `[x]` integration suite | `QUR-DOC-003`, `DFT-017` | doc, major |
| Quran spec home-action copy | `QUR-DOC-004`, `DFT-020` | doc, minor |
| Logo README Sources of Truth lists seven files against a 3-to-6 cap | `AIC-020`, `DSV-015` | doc, minor |
| Firebase is dead weight | `FB-001`, `CFG-005` | major, major (different rules, one fix) |
| `project.md` records Firebase as the backend | `FB-005`, `CFG-009` | doc, doc |
| No package decisions in `docs/decisions.md` | `DRO-001` (all packages), plus `FB-004`, `LST-007`, `LOC-011`, `NTF-033` | major, then four minor slices of the same gap |

The doc-row pairs are not just duplicated, they disagree. `DSV-004` says major, `NTF-023` says doc, for one stale sentence. `QIB-DOC-001` says doc, `DFT-013` says minor, for one wrong number. `AIC-020` and `DSV-015` even disagree on how many entries the same list has.

### One auditor files what another dismissed

| Question | Filed as violation | Dismissed as correct |
|---|---|---|
| Spec `Production` vs README `In development` | `DSV-007` (minor), `DSV-014` (minor) | `services/notifications.md` and `services/location.md` Dismissed: "exactly the lifecycle the standard describes" |
| A pending Goal in a shipped README | `DSV-011` (minor) | `services/location.md` Dismissed: "what the standard asks an agent to leave" |
| `abstract final class` with an unreachable private constructor | `AIC-004` (nit), `VOL-006` (nit) | `services/notifications.md` Dismissed: "harmless here" |
| Widget tests with no `meetsGuideline` call | `AZK-W-135` (major), `CORE-CTL-033` (major) | `features/azkar_widgets_tasbeeh.md` Dismissed: "the guidelines run on the views that compose these widgets" |
| `Failure` carrying user-facing text | `UTL-001`, `AZK-CB-001`, `AZK-CB-004`, `QIB-DATA-002`, `QUR-ERR-001` (major), `AZK-DD-011`, `QUR-ERR-002` (minor) | `features/salawat_repeat.md` Dismissed: "every feature state in the app does the same, so the rule text is what is out of step, not this file" |

The last one is the important one. Seven rows and one dismissal describe one architecture decision. Either the code is wrong everywhere and salawat has an unreported major, or `architecture.md:74` is the wrong doc and there should be one doc row. Nobody settled it, and the salawat auditor even wrote "recorded for the doc pass" without anyone picking it up.

### Contradictory recommendations inside one file

`core/widgets_controls.md`:
- `CORE-CTL-006` (major): delete `AppPrimaryButton` and `AppSecondaryButton` so the code matches the inventory's "one button identity".
- `CORE-CTL-029` (doc): the inventory is stale, regenerate it from `lib/core/widgets/`.
- `CORE-CTL-026` (minor): two dividers exist, so name both in the inventory.

Three findings about "code and inventory disagree", three different remedies. `CORE-CTL-006` is the only row in all 719 that recommends changing code to match a doc, which ground rule 1 forbids, and `CORE-CTL-029` says the doc is the thing that is wrong.

### One mechanical finding filed nine times

`TST-001` records "124 of 194 test files declare no `group`" with five examples. I verified the count: 194 files, 70 contain `group(`, so 124 without. That is the global row the README's own rule asks for. It is then re-filed per slice by `CLP-006`, `VOL-008`, `AIC-007`, `NTF-030`, `AZK-DD-018`, `CORE-CTL-034`, `CORE-OVS-053` and `AZK-WT-036`. Same for "extract one guard helper" (`LOC-003`, `MIC-003`, `NTF-006`) and for the four-viewport `TEST-SCROLL` rule (twelve rows across nine files).

## 4. Ground rules

| Rule | Result |
|---|---|
| 1. Code is the source of truth; never recommend changing code to match a doc | One breach: `CORE-CTL-006`, contradicted by `CORE-CTL-029` in the same file. Everything else is filed as a doc row, and `CORE-OVS-039`, `CORE-OVS-040`, `CORE-OVS-041` are model examples of doing it right against `ui.md`. |
| 2. Never flag code for following a `project.md` override | Clean. Every override I looked for (AppStrings, scaled `AppSize`, text scale 1.0, slivers only, portrait lock, RTL row order, LTR numeric islands, native form controls) is dismissed with the override named, and `QIB-*`/`THM-*` dismiss the breakpoint and scaling rules explicitly. |
| 3. Doc mismatches belong in `docs/`, which the ownership table gives to `tests-docs-config` (the row rule: "a finding that belongs to another file's scope ... do not list it as a violation"; ground rule 6 for `integration_test/`) | Breached 38 times. `features/quran.md` files 8 doc rows, `features/qibla.md` 8, `services/notifications.md` 7, `features/azkar_widgets_tasbeeh.md` 5, `services/location.md` 3, `services/app_icon.md` 3, `features/azkar_widgets_azkar.md` 2, `features/azkar_cubits.md` 1, `services/firebase.md` 1. Twelve of them duplicate a row `tests-docs-config` already filed, and in every pair the severities disagree because that auditor grades stale-spec defects major or minor rather than `doc`. `features/salawat_repeat.md` is the only feature file that followed the rule, putting its doc findings in Notes and saying why. |
| 4. Judge overflow, never adaptive layout | Clean. No row judges how a tablet looks. The viewport requirements come from `testing.md`, and `SLW-RP-018` correctly notes that the landscape case it removes is unreachable because of the portrait lock. |
| 5. `packages/` out of scope | Clean. `quran.md` judges only the app-side boundary, `QUR-BND-*` are all app files, and the package internals are dismissed explicitly. `config/assets.md` and `docs/docs_features.md` treat `local_library_maintenance.md` the same way. |

## 5. Missed high-severity

1. The native Kotlin layer, as above. No blocker hides in the salawat channel (I checked all five methods), but 717 lines of platform code went unreviewed and one of the two blockers in the whole audit came from a manifest question the merge side would have answered in a minute.
2. The salawat default sound disagrees with itself. `SalawatRepeatSound.defaultSound` is `salawat_nabi_4` and `docs/modules/features/salawat_repeat/README.md:250` says so, but `SalawatRepeatScheduler.kt:446` falls back to `"salawat_nabi_1"` (used at `:75`, `:160`, `:423`). Any reminder payload that omits the key plays a different recitation from the one the screen shows. Nobody filed it; `salawat_repeat.md` said the Kotlin side was not read.
3. Tests the rules forbid: none exist (no goldens, no `skip`, no `mocktail`), and `tests/conventions.md` dismisses them correctly. That class is genuinely clean.
4. Needless scrolling: well covered at screen level, but only because twelve rows re-derive the same four-viewport rule. Nothing is filed for `AppHelpDialog`'s unbounded `Column` being the shared paged help for three features except `CORE-OVS-001`, which is right.
5. Duplication that should live in core: over-covered rather than under. Five auditors filed roughly ten rows for one root cause (the sheet anatomy and the card surface). The one genuinely missing piece is that `AppSliverGrid` has no caller while a feature hand-builds a grid (`CORE-OVS-027` and `CORE-OVS-032` do file both halves).
6. Overflow risks: the highest-cost one is filed (`AZK-VW-005`), and I confirmed the test at `azkar_tasbeeh_home_view_test.dart:162` asserts `extentAfter > 0` on a scroll view that cannot scroll, so the suite records an overflow as a pass. `AZK-W-112` (trailing actions with no `Flexible`) is filed. No obvious overflow class is missing.

## 6. Prioritised shortlist of the real fixes

Ordered by what would actually hurt a user or a build, ignoring duplicates and nits.

1. `PLT-001`: the Android build cannot run on a clean clone. Two FlutterFire plugins are applied (`build.gradle.kts:8` and `:9`, the crashlytics one is not in the audit) and `google-services.json` is gitignored. Decide: remove both plugins, or document the file. Build-blocking.
2. `AZK-VW-005` / `AZK-WT-002`: the azkar home screen can push content past the viewport on a scroll view with `NeverScrollableScrollPhysics`, and its own test asserts the overflow as a pass. User-visible dead content. Fix the screen and invert the test.
3. `AZK-CB-006`: `applyCategoryUpdate` accepts an empty list, emits `AzkarLoaded` with zero items, divides by zero in `listProgress`, and `zikr_list_content.dart:77` indexes into it. Reachable by deleting the last zikr. Crash.
4. `CORE-OVS-009`: `AppStateView`'s screen variant pads the screen edge with `p24` where every other screen uses `shp` (16). It is the whole body of five screens, so this is an 8 px misalignment on every empty, error and permission state.
5. `CORE-OVS-007`: `AppStateHeader` caps the title and the message at two lines with ellipsis. Every failure path in the app renders through it, so long errors are silently cut.
6. `SLW-RP-001` / `CORE-OVS-025`: the salawat app bar floats, so scrolling hides the only save action while a draft is dirty. Fix the default in core, which closes both rows.
7. `SLW-RP-003`: `load()` drops the `Result` from `repository.resync()`, so a failed native re-arm still shows the reminder as on. Tells the user something untrue.
8. `SLW-RP-002`: no bottom inset on the salawat scroll body, so the last card sits under the gesture bar.
9. `UTL-007`: `AppLogger.error` and `warning` hard-code `report: true`, so every expected denial becomes a crash report once a sink is wired. Root cause of `NTF-013` and `QIB-DATA-007`.
10. `MIC-001` re-scoped: declare `RECORD_AUDIO` in the app manifest so the microphone flow does not depend on a vendored package's manifest, and record that the permission currently arrives by merge.
11. The web target: `PLT-006` points the splash at `assets/assets/svgs/logo.svg`, which does not exist, and `PLT-007` leaves two manifest icons pointing at names that are not in `web/icons/`. Both are user-visible on a shipped platform.
12. `PLT-002` + `PLT-003`: release signs with the debug keystore and ships unminified. Nothing can be published from this branch.
13. `QUR-PRES-007`, `SLW-RP-004`, `AZK-W-001`/`AZK-W-005`, `CORE-OVS-033` are one fix. Build one sheet body and delete four hand-built copies.
14. `CFG-001`: no `strict-*` and four missing lints. Every auditor worked around this by hand, which is why the audit has this many cast and ordering rows.
15. The one open architecture decision: `Failure` and state carry user-facing Arabic text. Settle it once. Either it is a major against every feature (seven rows already say so) or `architecture.md:74` is the doc that is wrong and there is one doc row. Do not leave seven majors and one dismissal standing against each other.
16. The unusable rows: fix `MIC-001`'s severity, rewrite `PLT-007`, correct the four `azkar_views` citations, and change `GIT-ENHANCE` to `GIT-ENFORCE`.

## 7. What the audit should do next

- Assign `.agents/` to an owner and read the nine skills. The rule index depends on them.
- Give the Kotlin layer to `config/platform.md` explicitly, and correct its "5 Kotlin files" to six.
- Add a dedupe pass before phase 2: one row per defect, the highest severity wins, the owning file keeps it.
- Move the 38 out-of-owner doc rows into `tests-docs-config`'s files or into Notes, and pick one severity for that class.
- Fix the four `azkar_views` line references and re-verify that file, since it is the only one where citations drifted.
- Resolve the `Failure` text question with the developer before phase 2 starts, because it decides whether seven rows are majors or one row is a doc fix.

# maktaba feature adoption plan

The `maktaba` branch is not merged. The feature is brought into our tree file by file, and every file is fixed to the current rules as it lands; what does not belong to the feature is dropped and listed below.

Branch: `maktaba` at `02d423e` (2026-12-10). Host: `final/refactor`, base `375022d`. Comparison: diverged, 36 ahead, 75 behind.
Feature audit: `violations/features/maktaba2.md` (24 rows: 1 blocker, 9 major, 9 minor, 3 nit, 2 doc).
Shape: `lib/features/maktaba` 259 files / 12,885 lines, `test/features/maktaba` 25 files / 5,013 lines, `assets/json/maktaba/openiti.json` 1.3 MB, 9 routes, 81 strings, 30 icons, 18 colours, 42 text styles, 8 storage keys, `dio ^5.11.1`.

## Decisions — settled

The developer approved whatever this plan recommends; each decision below is closed and is executed as written.

| # | Decision | Settled answer | Where it lands |
|---|---|---|---|
| D-1 | Add a network layer at all | Yes. maktaba ships dio with four public GitHub data sources and an on-device cache. Record it as a project decision and change the two `project.md` rows that say otherwise | `project.md` (HTTP client, offline), `docs/decisions.md` D-003 |
| D-2 | Where the client lives | One `Dio` in `core/di/app_injector.dart` with 15 s connect and 30 s receive timeouts, passed into `MaktabaRemoteDataSourceImpl`. No `Dio()` construction inside the feature | closes MKT-001 |
| D-3 | Offline strategy | Cache-first for catalog and book text, network-first for tafsir and hadith, freshness 7 days. Declared in the feature spec, shown as a state in the UI | closes MKT-008 |
| D-4 | Source pinning | Pin the three GitHub sources to a commit SHA per source and keep the jsDelivr toggle. Recorded in `MaktabaConstants` | MKT-008 |
| D-5 | `hideShia` content filter | Keep it, default off, as the branch has it. It is a user setting over source metadata, not a shipped editorial default. Recorded in the feature README's Decisions, not in the app's global decision log | feature README |
| D-6 | 1.3 MB `openiti.json` | Ship it, parse off the isolate on first use of the reader, not at startup (already `compute()`; move the trigger off `AppInitializer`) | `PERF-10`, `PERF-12` |
| D-7 | Branch `android/` changes | Dropped. They remove `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` and the light/dark launcher aliases that `rebuild/develop` added | see Dropped |
| D-8 | Old rules docs on the branch | Dropped. `docs/FEATURE_DOCS_RULES.md`, `docs/architecture/`, `docs/design_system/`, `docs/ui/`, `docs/superpowers/` were superseded by `.agents/` (`DEC-D001`) | see Dropped |
| D-9 | Branch `integration_test/` | Dropped. Six files written against the pre-playbook tree; `docs/backlog.md` owns rebuilding that suite | see Dropped |
| D-10 | Repository split into 14 files | Keep it, document it in the feature README's Architecture section as one class in cooperating files | MKT-015 |
| D-11 | Reader visual identity | Keep the paper/desk/ink palette, but as a `ThemeExtension` in `core/theme/colors/`, not literals in the feature | MKT-004, MKT-019 |

## Step 0 — nothing merges until this is done

Files: `docs/decisions.md`, `.agents/standards/project.md`, `violations/README.md` (no change), feature spec (draft).
- Add D-003 to `docs/decisions.md`: "Adds a network layer for maktaba (dio, four public data sources, on-device cache)" with the rejected alternative (bundling the whole library in the APK) and the date.
- `project.md` per-project decisions: HTTP client row from `n.a.` to `dio ^5.11.1`, one client in the injector; add an offline row with the cache-first strategy. Dependency list: add `dio`, `device_preview` and `flutter_localizations` (the last two are missing today and are filed as doc rows in `config/config.md`).
- Acceptance: `docs/decisions.md` has D-003; `project.md` has no row that contradicts the merge.

## Step 1 — additive core, no feature code yet

Files: `lib/core/error/failure.dart` (+`NetworkFailure`), `lib/core/utils/delayed_loading_mixin.dart` (new), `lib/core/constants/app_strings.dart` (81 `maktaba*` keys), `lib/core/theme/icons/app_icons.dart` (30 entries), `lib/core/theme/colors/app_colors_common.dart` (18 lines), `lib/core/theme/fonts/app_text_styles.dart` (42 lines), `lib/core/services/local_storage/app_storage_keys.dart` (8 keys).
- Do not take `lib/core/constants/app_map_keys.dart`: nothing in maktaba uses it (MKT-021).
- `flutter analyze` clean after the step. Nothing else in the repo changes behaviour.
- Closes: MKT-006 (keys), MKT-005 (icons, partially), MKT-021 (by omission).

## Step 2 — feature data and domain

Files: `lib/features/maktaba/data/**` (57 files), `lib/features/maktaba/domain/**` (39 files), `assets/json/maktaba/openiti.json`, `pubspec.yaml` (`dio`, `assets/json/maktaba/`).
- `maktaba_remote_data_source_impl.dart`: accept the injected `Dio` (MKT-001 closed).
- `maktaba_cache_data_source_impl.dart`: open through the store abstraction with the `AppStorageKeys` entry (MKT-006).
- `maktaba_recent_data_source_impl.dart`, `maktaba_downloaded_data_source_impl.dart`, `maktaba_reading_position_data_source_impl.dart`: wrap in `VersionedListStore` (MKT-007).
- `maktaba_constants.dart`: pinned refs per source (MKT-008); move the OpenITI URL builder beside the other three (MKT-022).
- `maktaba_repository_impl.dart`: one file per concern stays, header comment states it is one class (MKT-015).
- Acceptance: `flutter test test/features/maktaba/data test/features/maktaba/domain` green.

## Step 3 — feature presentation

Files: `lib/features/maktaba/presentation/**` (163 files).
- Move the 12 helpers out of `views/` into `widgets/` and `utils/` (MKT-009).
- `maktaba_reader_settings.dart`, `maktaba_navigation.dart`: resolve nothing; the cubit calls the use cases (MKT-002, MKT-003).
- `maktaba_reader_palette.dart`: becomes `core/theme/colors/maktaba_reader_palette.dart` as a `ThemeExtension`; `maktaba_cover_gold.dart`, `maktaba_category_display.dart:41` become tokens (MKT-004, MKT-019).
- 47 `Icons.` replaced with `AppIcons` entries (MKT-005).
- `maktaba_reader_scaffold.dart`: `SafeArea` out, `MediaQuery.paddingOf` in (MKT-010).
- `maktaba_font_size_preview.dart`, `maktaba_settings_font_section.dart`, `maktaba_passage_card.dart`: use the `AppTextStyles` override helper (MKT-011).
- `maktaba_recent_row.dart`: `AppSliverList` (MKT-012).
- Seven raw `SizedBox` values become tokens (MKT-013).
- `maktaba_reader_continuous_body.dart` keeps its `ListView.builder`: it is a bounded inner reading column, allowed by `UI-LAYOUT`, and the exception is recorded in the feature README.
- Acceptance: `flutter analyze` clean; the reader renders in both themes at 200% text scale.

## Step 4 — wiring

Files: `lib/core/di/features/maktaba_di.dart`, `lib/core/router/features/maktaba_router.dart`, `lib/core/router/app_routes.dart`, `lib/core/di/app_initializer.dart`, `lib/core/router/views/settings_view.dart`.
- Port `maktaba_di.dart` unchanged (data sources, repository and use cases lazy singleton, cubits factory — already correct).
- Port `maktaba_router.dart` with the `?? ''` fallbacks replaced by a redirect to `AppRoutes.maktabaView` (MKT-014).
- Add the 9 route constants, 3 parameter constants and the path builder to `app_routes.dart`.
- Register `setupMaktabaDependencies(sl)` in `app_initializer.dart` in the feature-DI position.
- Port the settings entry row into `core/router/views/settings_view.dart` (the branch edits the old path).
- Acceptance: all 9 routes reachable from the app; back navigation returns to settings.

## Step 5 — tests

Files: `test/features/maktaba/**` (25 files), plus the feature harness and fake.
- Land as they are, paths already mirror `lib/`.
- Add the three accessibility guidelines to each of the 9 view tests (MKT-017) and an RTL locale to the 8 that run LTR (MKT-018).
- Split `maktaba_repository_impl_test.dart` (993 lines) by concern (MKT-016).
- Tests that must exist before merge: the 9 view tests, 7 cubit tests, repository, parser, constants, use-case and normaliser tests, plus one test that proves a failed download surfaces a `Failure` state and one that proves a missing route parameter redirects.
- Acceptance: `flutter test` green, and the new tests fail if the injected `Dio` is removed.

## Step 6 — docs

Files: `docs/modules/features/maktaba/spec.md` (from `docs/features/maktaba/spec.md`), `docs/modules/features/maktaba/README.md`, `docs/modules/README.md`, `screenshots/maktaba/` (developer captures).
- Move both files to `docs/modules/features/maktaba/` (MKT-023).
- Add the index row to `docs/modules/README.md`: Maktaba, In development, README, Spec.
- Ask the developer to confirm Goal, Out of Scope and Open Questions, which the branch filled in itself (MKT-024); keep them "Pending" until answered.
- Add the decisions from this plan to the feature README's Decisions section (D-1 to D-11 as they affect the feature), keep `Last reviewed` current, and add `maktaba_reader_continuous_body`'s exception to Edge Cases.
- Acceptance: `docs/modules/README.md` lists the feature; the spec has no agent-authored Goal/Out of Scope/Open Questions.

## Step 7 — close-out

- `dart format .`, `flutter analyze` (zero warnings), `flutter test`.
- Manual pass: the 9 routes in light and dark, 200% text scale, offline (airplane mode) on the catalog and the reader, a download and a delete, and the settings entry.
- Verify no file under `packages/` changed.

## Dropped, and why

| Path | Files | Reason |
|---|---|---|
| `android/app/src/main/res/mipmap-*/ic_launcher_*.png` | 15 | The branch's icon set replaces the light/dark launcher aliases `rebuild/develop` ships |
| `android/app/src/main/AndroidManifest.xml` | 1 | Removes `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` and the launcher `activity-alias` pair |
| `android/local.properties` | 1 | Machine-local file |
| `pubspec.yaml` splash entries | 4 lines | Replaces `splash_light`/`splash_dark` with one `splash.png` |
| `assets/native/splash.png`, `assets/svgs/logo.svg` | 2 | Belong to the dropped splash change |
| `integration_test/*` | 6 | Written against the pre-playbook tree; `docs/backlog.md` owns the rebuild |
| `docs/FEATURE_DOCS_RULES.md`, `docs/architecture/`, `docs/design_system/`, `docs/ui/`, `docs/superpowers/` | 24 | Superseded by `.agents/` (`DEC-D001`); merging them restores the rules system D-001 deleted |
| `docs/features/{azkar,location,notifications,qibla,quran}/` | 11 | The branch's copies of docs that now live under `docs/modules/` |
| `lib/core/widgets/views/*`, `lib/core/widgets/cards/*` and the other old core paths | 22 | Same widgets at pre-restructure paths; the host's `core/widgets/<group>/` versions win |
| `screenshots/azkar`, `screenshots/qibla`, `screenshots/quran` | 74 | Stale captures; screenshots are taken by the developer per change |
| `flutter_launcher_icons` images and `web/` changes | — | Not part of the feature |

## Order and effort

Steps 1-2 are mechanical and low risk. Step 3 carries the real work (palette, icons, view split). Step 4 is small but must land with 3 to compile. Steps 5-6 are documentation and test debt. Estimated 2-3 focused days, one commit per step, tests green at each step.

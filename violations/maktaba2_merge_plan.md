# maktaba2 merge plan

Branch audited: `maktaba` at `02d423e` (2026-12-10, "docs(maktaba): document the no-Latin policy"). `elmaktaba` (`3486997`, 2026-12-08) carries no maktaba feature code, only the playbook adoption, so `maktaba` is the branch to merge. Compare against `rebuild/develop` = `375022d`: **diverged, 36 ahead, 75 behind**.

## 1. The branch cannot be merged

Its base predates the playbook, the docs reorganisation, the icon-switching launcher, the battery-optimisation permission and the light/dark splash split. `git merge` would revert about 394 files, including `.agents/` (the whole rules system), `docs/modules/`, the `AppSliver*` core widgets and the widget restructure (`core/widgets/<group>/`). Every file the branch "modifies" under `android/` and `docs/` is a regression.

Merge by area, not by branch. Take the feature and its wiring; leave everything else at `rebuild/develop`.

## 2. What it brings

| Area | Content |
|---|---|
| Feature code | `lib/features/maktaba/**` — 259 Dart files, 12,885 lines: data (constants 22, data_sources 14, repositories 14, parsers 7), domain (entities 9, use_cases 21, repositories 5, enums 3, utils 1), presentation (widgets 68, reader 35, cubits 31, views 21, utils 8) |
| Tests | `test/features/maktaba/**` — 25 files, 5,013 lines (cubit, repository, parser, use-case, normaliser, 9 view tests, a harness and a fake repository) |
| Core wiring | `core/di/features/maktaba_di.dart` (126), `core/router/features/maktaba_router.dart` (92), 9 routes + 3 params + a path builder in `app_routes.dart`, `NetworkFailure` in `failure.dart`, `core/utils/delayed_loading_mixin.dart`, `core/constants/app_map_keys.dart` |
| Core surface added | 81 `maktaba*` keys in `AppStrings`, 30 icon entries, 18 colour lines, 42 text-style lines, 8 `AppStorageKeys` (all `maktaba_*`, snake_case) |
| Dependency | `dio: ^5.11.1` (the project has no HTTP layer today) and `integration_test` in dev |
| Asset | `assets/json/maktaba/openiti.json`, 1.3 MB, declared as `assets/json/maktaba/` |
| Routes (9) | `/maktaba`, `/maktaba/books/:categoryKey`, `/maktaba/book/:bookId`, `/maktaba/reader/:bookId`, `/maktaba/tafsir/:tafsirSlug`, `/maktaba/tafsir/:tafsirSlug/:surahNumber`, `/maktaba/search`, `/maktaba/my-books`, `/maktaba/settings` |
| Network | Books, tafsir and hadith are fetched from `raw.githubusercontent.com` (quran-api, tafsir_api, hadith-api, OpenITI) with an optional `cdn.jsdelivr.net` mirror toggle |

## 3. What to take, and what not to

Take:
1. `lib/features/maktaba/**` as-is (no cross-feature imports; it uses `core` only).
2. The core additions: `maktaba_di.dart`, `maktaba_router.dart`, the `app_routes.dart` block, `NetworkFailure`, `delayed_loading_mixin.dart`, `app_map_keys.dart`, the strings, icons, colours, text styles and storage keys.
3. `test/features/maktaba/**` (paths already match `TEST-4`).
4. `assets/json/maktaba/openiti.json` plus the pubspec asset entry.
5. The maktaba entry in the settings view (the branch edits its old `core/widgets/views/settings_view.dart`; port the row to `core/router/views/settings_view.dart`).

Do not take:
1. `android/**` (15 launcher PNGs, `local.properties`, manifest): the branch removes `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` and the launcher `activity-alias` pair.
2. The pubspec splash edits (`splash.png` replacing `splash_light`/`splash_dark`).
3. `assets/native/splash.png`, `assets/svgs/logo.svg` and the branch's screenshots.
4. `integration_test/*` (6 files written against the old tree). `docs/backlog.md` owns rebuilding that suite.
5. `docs/FEATURE_DOCS_RULES.md`, `docs/architecture/`, `docs/design_system/`, `docs/ui/`, `docs/superpowers/`: superseded by `.agents/` (`DEC-D001`). Merging them re-creates the old rules system `D-001` deleted.
6. `docs/features/maktaba/*` in place: move to `docs/modules/features/maktaba/` and rewrite to `DOC-SPEC-*` / `DOC-README` (Parts, mandatory Out of Scope, QA Part, `Last reviewed`, index row in `docs/modules/README.md`).

## 4. What must change for it to work like the rest

Blocking correctness:
1. **Dio is created ad hoc**: `MaktabaRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? Dio();` — no base options, no timeouts, no cancellation, no shared client (`DATA-HTTP`). One client built in `core/di`, timeouts set, requests cancelled when the reader is disposed, status mapped to a typed `Failure`.
2. **`sl<>` resolved outside the three allowed sites** (`ARCH-DI-4`): `presentation/reader/maktaba_reader_settings.dart:16,26` and `presentation/utils/maktaba_navigation.dart:56,69` resolve use cases directly. Move into the cubit.
3. **Raw colours** (`UI-7`): a full reader palette in `presentation/reader/maktaba_reader_palette.dart` (13 colours × 2 themes) plus `maktaba_cover_gold.dart:5`, `maktaba_category_display.dart:41`. Move into the palette files and the theme extension; the reader's paper/desk/ink identity needs tokens, not literals.
4. **`Icons.` used 47 times** in feature code (`UI-1`): every one belongs in `AppIcons`.
5. **`ListView.builder` twice** (`maktaba_recent_row.dart:22`, `maktaba_reader_continuous_body.dart:22`) against `PROJ-OVR-4`. The reader's continuous body is a deliberate inner scroll (`UI-LAYOUT` allows a bounded inner area); the recent row must become `AppSliverList`.
6. **`SafeArea` at `maktaba_reader_scaffold.dart:36`** wrapping the reader body (`UI-SAFE`) — confirm whether it sits around a scrollable and replace with `SliverSafeArea`/padding.
7. **21 files in `presentation/views/`**, of which 12 are helpers (`maktaba_reader_actions`, `_body`, `_document_apply`, `_document_build`, `_document_sync`, `_lifecycle`, `_state_fields`, and the four tafsir equivalents). Only `*_view.dart` belongs in `views/`; the rest are widgets (`ARCH-FOLD`, `UI-WIDGETS`).
8. **`NetworkFailure` is new to `failure.dart`** — allowed by `ARCH-ERR`, but add it to `docs/decisions.md` with the rest.
9. **Persisted lists** (`maktabaRecentBookIds`, `maktabaDownloadedBookIds`, `maktabaReadingPositions`): confirm the `{version, items}` envelope via `VersionedListStore` (`PROJ-DATA`) or migrate.
10. **Arabic literals in data/domain** (7 files, including the text normaliser): confirm they are data and regexes, not user-facing strings (`PROJ-OVR-1` keeps UI strings in `AppStrings`).
11. **Downloads and storage permissions**: the feature writes book text and a cache; check the manifest needs and the permission rationale (`DATA-PERM`), and that nothing is written to a path that scoped storage blocks.

Decisions the developer must make before merge:
1. **Adding a network layer at all.** `project.md` records "HTTP client n.a. — no remote API layer" and "no backend = no sync, no accounts". maktaba breaks that: dio, four external GitHub sources, an on-device download cache. Needs `project.md` rows (HTTP client, JSON, offline strategy) and a `docs/decisions.md` entry.
2. **`hideShia`** (`maktaba_settings_entity.dart:6`): a content-filter setting over hadith sources. It is a product and editorial decision, not a code decision. It needs an explicit call, plus a decision-log entry either way.
3. **Source fragility**: books come from `raw.githubusercontent.com` with a jsDelivr fallback. No version pinning beyond branch names (`1`, `main`, `master`). Decide whether the app ships a fallback bundle or accepts runtime failure (`DATA-OFFLINE` requires a declared strategy per data type).
4. **The 1.3 MB `openiti.json`** parsed at startup or on first use: check `PERF-10` (off-isolate) and whether it can be deferred (`PERF-12`).

## 5. Order of work

1. Decisions first: `project.md` rows and `docs/decisions.md` entries (network layer, dio, external sources, `hideShia`, offline strategy). No code before this.
2. Additive core: `NetworkFailure`, `delayed_loading_mixin.dart`, `app_map_keys.dart`, the 81 strings, icons, colours, text styles, storage keys. `flutter analyze` clean.
3. `lib/features/maktaba/**` with imports fixed to the current core paths (`core/widgets/views/settings_view.dart` → `core/router/views/settings_view.dart`, widget groups per the current `core/widgets/<group>/` layout).
4. `maktaba_di.dart`, `maktaba_router.dart`, `app_routes.dart` block, `app_initializer` registration, settings row.
5. `test/features/maktaba/**` green.
6. The 11 conformance fixes above, one commit per kind (`refactor(maktaba): ...`), tests passing unchanged.
7. Docs: `docs/modules/features/maktaba/{spec,README}.md` in the playbook shape, row in `docs/modules/README.md`, screenshots requested from the developer.
8. Verification: `dart format .`, `flutter analyze` zero warnings, `flutter test`, then a manual pass of the nine routes in both themes and at 200% text scale.

## 6. Effort

Feature code and tests land almost as-is (steps 2-5, low risk, mostly mechanical import and path fixes). The real work is steps 1 and 6: the network-layer decision, the dio client, the GetIt leaks, the reader palette tokenisation, the 47 icons and the `presentation/views` split. Estimate 2-3 days of focused work, one commit per step.

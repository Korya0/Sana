# maktaba2 violations

- Owner: audit lead (phase 2)
- Scope: `lib/features/maktaba/**` (259 files, 12,885 lines) and `test/features/maktaba/**` (25 files, 5,013 lines) as they stand on branch `maktaba` at `02d423e`
- Base commit for the host repo: `375022d33446b48446f8790e369be9b108782761`. Feature citations are `maktaba:lib/features/...` from `02d423e`
- Rule index, severity key and row format: `violations/README.md`
- Method: mechanical sweeps over the branch tree plus file reads of the cubits, repositories, reader, router, DI, settings entity and the feature docs. Counts below are from those sweeps.

## Summary

| Severity | Count |
|---|---|
| blocker | 1 |
| major | 9 |
| minor | 9 |
| nit | 3 |
| doc | 2 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| MKT-001 | `maktaba:lib/features/maktaba/data/data_sources/maktaba_remote_data_source_impl.dart:8` | `DATA-HTTP` | blocker | `MaktabaRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? Dio()` builds its own client: no base options, no timeouts, no cancellation, no single instance in the injector. Every download hangs indefinitely on a dead network | One `Dio` built in `core/di` with connect/receive timeouts, passed in; requests cancelled when the reader closes; status mapped to a typed failure |
| MKT-002 | `maktaba:lib/features/maktaba/presentation/reader/maktaba_reader_settings.dart:16,26` | `ARCH-DI-4` | major | Resolves `GetMaktabaSettingsUseCase` and `UpdateMaktabaSettingsUseCase` through `sl<>` inside presentation, outside the three allowed sites | Inject both through `MaktabaReaderCubit` and call them from the cubit |
| MKT-003 | `maktaba:lib/features/maktaba/presentation/utils/maktaba_navigation.dart:56,69` | `ARCH-DI-4` | major | Same leak in a navigation helper: `GetMaktabaReadingPositionUseCase` and `MarkMaktabaBookOpenedUseCase` resolved from the container | Move both calls into the cubit that owns the navigation result |
| MKT-004 | `maktaba:lib/features/maktaba/presentation/reader/maktaba_reader_palette.dart:42-70` | `UI-7` | major | 13 raw colours in the light palette and 13 in the dark one, outside any palette file, plus `widgets/common/maktaba_cover_gold.dart:5` and `utils/maktaba_category_display.dart:41` | Move the reader palette into `core/theme/colors/` as a `ThemeExtension`; keep the two cover colours as named tokens |
| MKT-005 | 24 files under `maktaba:lib/features/maktaba/presentation/`, 47 `Icons.` references (e.g. `widgets/maktaba_cache_card.dart`, `views/maktaba_my_books_view.dart`, `views/maktaba_reader_actions.dart`) | `UI-1` | major | Icon data literals in widgets; the app requires every icon through `AppIcons` | Add the 47 icons to `AppIcons` (30 are already added by the branch) and reference them by name |
| MKT-006 | `maktaba:lib/features/maktaba/data/data_sources/maktaba_cache_data_source_impl.dart:15` | `DATA-STORAGE` | major | Opens a Hive box directly (`Hive.openBox<dynamic>(...)`) with a box name of its own instead of going through the project's store abstraction and `AppStorageKeys` | Add the box name to `AppStorageKeys` and open through a store wrapper like the rest of the app |
| MKT-007 | `maktaba:lib/features/maktaba/data/data_sources/maktaba_recent_data_source_impl.dart`, `maktaba_downloaded_data_source_impl.dart`, `maktaba_reading_position_data_source_impl.dart` | `PROJ-DATA` | major | The three persisted lists are stored as bare lists. No `{version, items}` envelope, no `VersionedListStore`, no read fallback, so any shape change silently drops user data | Wrap all three in `VersionedListStore` with the pinned keys the project tests expect |
| MKT-008 | `maktaba:lib/features/maktaba/data/constants/maktaba_constants.dart:15,20,25,30` | `DATA-OFFLINE` | major | Four external sources (`raw.githubusercontent.com` for quran-api, tafsir_api, hadith-api and OpenITI) with no declared offline strategy and no pinned refs beyond branch names (`1`, `main`, `master`) | Declare cache-first with a freshness limit in the feature spec, pin a commit or tag per source, and show the offline state |
| MKT-009 | `maktaba:lib/features/maktaba/presentation/views/` (12 of 21 files) | `ARCH-FOLD` | major | Non-view helpers live in `views/`: `maktaba_reader_actions`, `maktaba_reader_body`, `maktaba_reader_document_apply`, `maktaba_reader_document_build`, `maktaba_reader_document_sync`, `maktaba_reader_lifecycle`, `maktaba_reader_state_fields`, and the five tafsir equivalents | Only `*_view.dart` stays in `views/`; move the rest to `presentation/widgets/` (reader) and `presentation/utils/` (lifecycle and state fields) |
| MKT-010 | `maktaba:lib/features/maktaba/presentation/reader/maktaba_reader_scaffold.dart:36` | `UI-SAFE` | major | `SafeArea` wraps the reader body, which is a scrolling `ListView` (`maktaba_reader_continuous_body.dart:22`), so the paper column is clipped while scrolling | Drop the `SafeArea` and take the bottom inset from `MediaQuery.paddingOf` |
| MKT-011 | `maktaba:lib/features/maktaba/presentation/widgets/maktaba_font_size_preview.dart:35`, `maktaba_settings_font_section.dart:42,77`, `widgets/common/maktaba_passage_card.dart:58` | `UI-TEXT` | minor | `.copyWith(fontSize:)` on app text styles instead of the sanctioned override helper | Expose a reader text-size helper in `AppTextStyles` and use it at the four sites |
| MKT-012 | `maktaba:lib/features/maktaba/presentation/widgets/maktaba_recent_row.dart:22` | `PROJ-OVR-4` | minor | `ListView.builder` where the project allows only `AppSliverList`/`AppSliverGrid` | Convert to `AppSliverList` |
| MKT-013 | `maktaba:lib/features/maktaba/presentation/reader/maktaba_reader_top_bar.dart:29,53`, `reader/maktaba_reader_page_skeleton.dart:30`, `reader/maktaba_tafsir_marker.dart:30,41`, `reader/maktaba_running_head.dart:39`, `reader/maktaba_hadith_row.dart:49` | `UI-12` | minor | Raw `SizedBox(width: 4/7/10/12)` and `SizedBox(height: 18)` instead of `AppGap`/`AppSize` tokens | Replace the seven with the nearest token |
| MKT-014 | `maktaba:lib/core/router/features/maktaba_router.dart:28,36,44,52` | `ARCH-ROUTER` | minor | Every path parameter falls back to `?? ''` when absent, so a malformed deep link opens a view with an empty id instead of a safe route | Redirect to `AppRoutes.maktabaView` when a required parameter is missing |
| MKT-015 | `maktaba:lib/features/maktaba/data/repositories/maktaba_repository_impl.dart:27` with 13 sibling files (`maktaba_repository_files.dart`, `_content`, `_tafsir`, `_search`, ...) | `ARCH-FOLD` | minor | One `MaktabaRepositoryImpl` class spread over 14 files with no documented reason; the folder reads as 14 repositories and the `Impl` is untraceable | Keep one file for the class or make the split explicit in the feature README's Architecture section |
| MKT-016 | `maktaba:test/features/maktaba/data/repositories/maktaba_repository_impl_test.dart:1` (993 lines) | `STYLE-SIZE` | minor | One test file at 993 lines, three times the guideline | Split by repository concern, one group per file |
| MKT-017 | `maktaba:test/features/maktaba/presentation/views/` (9 view tests) | `TEST-7` | minor | No `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline` or `textContrastGuideline` in any view test | Add the three guideline assertions to each view test |
| MKT-018 | `maktaba:test/features/maktaba/` (25 files) | `TEST-PAT-WIDGET` | minor | One file sets an RTL locale or `Directionality`; the app ships Arabic RTL only, so eight view tests run in LTR | Wrap every view test in the app's RTL locale |
| MKT-019 | `maktaba:lib/features/maktaba/presentation/widgets/maktaba_reader_palette` consumers: `reader/maktaba_paper_page.dart`, `reader/maktaba_reader_desk.dart`, `reader/maktaba_page_corner_painter.dart` | `UI-8` | minor | The reader's paper/ink palette is a parallel colour system; error, divider and shadow roles in it are not mapped to the theme's roles | Map the reader palette onto the theme extension's roles so a theme change reaches it |
| MKT-020 | `maktaba:lib/features/maktaba/domain/use_cases/get_maktaba_downloaded_books_use_case.dart:15` | `STYLE-COMMENT` | nit | English comment quoting an Arabic UI label (`«كتبي»`); comments are English and do not carry user copy | Describe the destination in English |
| MKT-021 | `maktaba:lib/core/constants/app_map_keys.dart:1-14` | `STYLE-ORG` | nit | New constants file with no consumer in this feature (it holds qibla map keys); it is unrelated to maktaba | Leave it out of the merge unless qibla adopts it |
| MKT-022 | `maktaba:lib/features/maktaba/data/repositories/maktaba_repository_downloads.dart:80-81` | `DATA-LAYER` | nit | URL construction for the OpenITI source lives in the repository, not the data source or constants | Move the URL builder beside the other three in `MaktabaConstants` |
| MKT-023 | `maktaba:docs/features/maktaba/README.md:1`, `spec.md:1` | `DOC-LAYOUT` | doc | The feature docs sit at `docs/features/maktaba/`, which the playbook replaced with `docs/modules/features/<feature>/` (`DEC-D001`) | Move to `docs/modules/features/maktaba/` and add the row to `docs/modules/README.md` |
| MKT-024 | `maktaba:docs/features/maktaba/spec.md:9,222,248` | `DOC-SPEC-4` | doc | The spec's Goal, Out of Scope and Open Questions are filled by the agent, which the standard reserves to the developer | Ask the developer to confirm or rewrite the three sections before the merge lands |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `lib/features/maktaba/domain/**` | `ARCH-DIR` | Zero Flutter imports and zero data imports in the domain layer |
| `presentation/cubits/**` | `ARCH-CUBIT` | 8 sealed states, all variants in the same file; no `BuildContext` in any cubit; no cubit calls another cubit; no `isClosed` gap (no cubit with an `await` lacks the check) |
| `presentation/views/maktaba_search_view.dart:35` | `PROJ-GOT-6` | The `TextEditingController` is a `State` field, disposed at `:39` |
| `data/data_sources/maktaba_remote_data_source_impl.dart:20,49` | `ARCH-ERR` | The thrown `MaktabaDownloadException` is caught and converted at `data/repositories/maktaba_repository_files.dart:74` |
| `data/repositories/*` | `ARCH-ERR` | 71 `Result<` returns, 55 `Failure` uses, 0 bare `catch`, 0 `on Exception` |
| `lib/features/maktaba/**` | `AGENTS-2` | No feature imports another feature |
| `presentation/**` | `UI-A11Y` | 18 `Semantics`/`semanticLabel`/`tooltip` uses; `AppPressable` used 7 times, no `GestureDetector` or `InkWell` |
| `presentation/**` | `UI-OVERLAY` | No `SnackBar`, no raw `showDialog`/`showModalBottomSheet`; `AppToast` 6 times, `AppBottomSheet` 4, `AppSheetHeader` 1 |
| `presentation/**` | `PROJ-WIDGETS` | `AppSectionCard` 17, `AppGap` 65, `AppStateView` 6, `AppSliverList` 5, `AppSliverGrid` 4, `Skeletonizer` 2 |
| `test/features/maktaba/**` | `TEST-2`, `TEST-3`, `TEST-6` | No `mocktail`, no `Future.delayed`/`sleep`, no `skip:`; 8 `reset()` calls, 9 `expectNoExtraScroll` calls |
| `data/**` | `PERF-10` | Three `compute()` calls offload the catalog, tafsir and content parsing |
| `lib/features/maktaba/**` | `AGENTS-7` | No secrets, tokens or credentials in code or assets; the four source URLs are public data endpoints |

## Notes for the next auditor

- The branch's own docs are unusually good: the spec has 7 Parts plus a QA Part, the README has `Last reviewed`, `Status`, Sources of Truth and five decisions (D-001 to D-005), 181 lines. Only the path and the developer-owned sections are wrong.
- `hideShia`, `hideHomeTotal` and `useJsDelivr` are settings, not defects. `hideShia` filters hadith sources and needs a product decision, recorded in the merge plan.
- Not adopted from the branch: its `android/` changes (they remove `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` and the launcher aliases), the splash pubspec edits, its `docs/architecture|design_system|ui|superpowers` trees, its `integration_test/` files and its screenshots. See the merge plan.
- Row count if the branch is merged as planned: this file's 24 rows all land, because every one of them is in code the merge keeps.

# Quran Feature — Compliance, Coverage & Home Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move the Quran landing actions onto the Home screen, remove the Quran bottom-nav tab, resolve all 16 rule violations found in the audit, add full unit/widget/integration coverage, capture the required screenshots, and close the Quran feature as Stable.

**Architecture:** The Quran reader becomes a single pushed route outside the shell (Qibla pattern), so the shell and its bottom nav disappear automatically while reading. The four landing actions move into a reusable `QuranReadingSection` widget mounted by a thin `HomeView`. `quran_router.dart` owns all Quran route declarations and the reader-path predicate; shared files keep no Quran-specific code. Each state and each section becomes its own widget file; scroll containers follow the single `CustomScrollView` template with `extentAfter == 0` regression tests.

**Tech Stack:** Flutter / Dart, `go_router`, `flutter_bloc`, `get_it`, local `packages/quran_library` (downloaded locally — exempt from app rules), `flutter_test` + `integration_test`.

**Spec:** `docs/features/quran/spec.md`

## Global Constraints

- Documentation is written entirely in English; code identifiers, class names and file paths are never translated (`docs/FEATURE_DOCS_RULES.md` §2).
- Every route-level screen is `Scaffold(body: CustomScrollView(slivers: [...]))`; `SafeArea`/`Padding` never wrap the scroll view (`docs/ui/01_layout.md` §1, §8).
- No `ListView`, `GridView`, or `SingleChildScrollView` reachable from a sliver (`docs/ui/01_layout.md` §1, `docs/ui/05_scroll.md` §2).
- `extentAfter == 0` at 320×640 and 400×900, with and without a 47 px top inset, and at text scaler 1.5 (`docs/ui/05_scroll.md` §1, §5, §6).
- Every user-facing string lives in `AppStrings`, in Modern Simplified Fusha; no inline Arabic and no dialect (`docs/ui/03_text.md` §2).
- Every pixel is `AppSize.*`; every non-pixel threshold is `AppConstants.*`; `AppGap` takes only `p*` tokens (`docs/design_system/02_tokens.md` §1, §2).
- Theme-dependent values resolve through `context.color.*` inside the overlay builder — never captured before `showDialog`/`showModalBottomSheet` (`docs/design_system/01_theme.md` §1).
- Every pressable surface is `AppPressable`; the 48×48 unscaled tap floor is never clamped by a `SizedBox` outside it (`docs/ui/04_tap.md` §1, §3).
- Feature wiring: routes in `core/router/features/<feature>_router.dart`, DI in `core/di/features/<feature>_di.dart`; shared entry points never hold feature code (`docs/architecture/03_code_conventions.md` §Feature wiring).
- Every public method is covered by a test; success and failure paths assert the effect, not just the state type (`docs/architecture/03_code_conventions.md` §Tests).
- `spec.md` is permanent; while it exists the README status is `In development`; after production confirmation set `Production (confirmed YYYY-MM-DD)` and keep the spec (`docs/FEATURE_DOCS_RULES.md` §3, §6.5).
- Any visible change requires a fresh screenshot under `screenshots/quran/<screen>_<state>_<light|dark>.png`, replacing stale files and referenced from the README (`docs/FEATURE_DOCS_RULES.md` §6.7).
- `flutter analyze` must print `No issues found!`; `flutter test` must pass; `flutter test integration_test` must pass before closing the feature.

## Review Focus

- Reader route pushed from Home while the shell branch index is 1 or 2 → the whole shell including the bottom nav must disappear and Back must return to Home, not to a stale branch (Task 1 test: `pushing the reader hides the shell and back returns home`).
- Reader opened with `QuranLibraryShortcut.quranIndex` / `quranSearch` / `quranBookmarks` → the matching library bottom-sheet tab must open exactly once on entry (Task 1 test: `each shortcut opens its matching library tab`).
- Error state on a 320 px screen with a 47 px top inset at text scaler 1.5 → no extra scroll extent (`extentAfter == 0`) despite `AppErrorView`'s internal scroll view (Task 3 test: `error state does not scroll when its content fits`).
- Tapping the microphone action while permission is permanently denied, then returning from Settings → the denied state refreshes and no double action fires (Task 4 test: `returning from settings rechecks permission and fires once`).
- Theme flips while the fonts dialog is open → the dialog repaints with the new theme because colors are resolved inside the builder (Task 4 test: `fonts dialog follows theme changes while open`).

## Audit Baseline

The audit of `lib/features/quran` against `docs/` found **2 Critical, 9 Important, 5 Minor** violations. Every one is assigned to a task below; none is left for the executor to rediscover.

| ID | Severity | Violation (short) | Task |
|---|---|---|---|
| C1 | Critical | Quran landing route uses `SafeArea` + `Padding` wrappers, no `CustomScrollView` | 1 |
| C2 | Critical | `AppErrorView` in `SliverFillRemaining` without `fillHeight` → `extentAfter > 0` | 3 |
| I1 | Important | No `quran_router.dart`; feature routes inline in `app_router.dart` | 1 |
| I2 | Important | `isQuranReader` feature logic in shared shell / `MainView` | 1 |
| I3 | Important | Loading/error states inline; raw `CircularProgressIndicator`, no `Skeletonizer` | 3 |
| I4 | Important | Dialog style/color captured before `showDialog`; uses outer `context` | 4 |
| I5 | Important | Raw `SnackBar` instead of `AppToast` (two sites) | 4 |
| I6 | Important | Outer `SizedBox` + `minWidth: 0` clamp the 48 px tap floor | 2 |
| I7 | Important | Raw `9` font size and `AppSize.f11 * .9` multipliers | 2 |
| I8 | Important | Zero tests under `test/features/quran/`; no scroll invariant test | 6, 7, 8 |
| I9 | Important | Screenshots referenced in README but `screenshots/quran/` is empty | 8, 9 |
| M1 | Minor | README Sources of Truth lists 9 entries incl. a directory | 8 |
| M2 | Minor | Spec says «بحث», code says «البحث» | 7 |
| M3 | Minor | Goal still says "continue-reading button" | 7 |
| M4 | Minor | Widget-factory methods instead of private widget classes | 2 |
| M5 | Minor | Two comments exceed the 1–4 word rule | 2, 4 |

---

### Task 1: Move the landing into Home and make the reader a pushed route

> **Completed 2026-11-30.** Deviations from the original wording: no `isQuranReaderPath` helper and no separate `quranReaderRoute` symbol were needed — a single top-level entry in `quranRoutes` hides the shell automatically, so `MainView` keeps no reader-specific flag. `flutter analyze` and all 906 tests passed after this task.

**Files:**
- Create: `lib/core/widgets/views/home_view.dart`
- Create: `lib/core/router/features/quran_router.dart`
- Modify: `lib/core/router/app_router.dart`
- Modify: `lib/core/widgets/navigation/main_view.dart`
- Modify: `lib/core/router/app_routes.dart`
- Delete: `lib/features/quran/presentation/views/quran_home_view.dart` (its section widget survives in Task 2)
- Test: `test/features/quran/presentation/views/quran_home_view_test.dart`

**Interfaces:**
- Consumes: `QuranReadingSection` (Task 2), `QuranView` (existing), `QuranLibraryShortcut` (existing), `AppRoutes` (existing).
- Produces: `quranRoutes` (`List<GoRoute>`), `quranReaderRoute` (`GoRoute`), `isQuranReaderPath(String path) → bool`, `HomeView` (`StatelessWidget`), single `AppRoutes.quranReaderView = '/quran/reader'`.

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('reader route hides the shell and back returns home', (tester) async { ... });
testWidgets('each shortcut opens its matching library tab', (tester) async { ... });
```
Pump the real `AppRouter.router` with `QuranHomeView` moved to `HomeView`; assert no `AppBottomNavBar` while on `/quran/reader`, and `AppBottomNavBar` present on `/`.

- [ ] **Step 2: Run it to verify it fails**

Run: `flutter test test/features/quran/presentation/views/quran_home_view_test.dart`
Expected: FAIL — `HomeView` and `quranRoutes` do not exist yet.

- [ ] **Step 3: Create `quran_router.dart` and rewire**

Move both route builders from `app_router.dart:68-91`. Declare `quranReaderRoute` as a **top-level** `GoRoute(path: AppRoutes.quranReaderView, name: ..., builder: ...)` (Qibla pattern, not a shell branch), parse `state.extra` into `QuranLibraryShortcut` there, and export `isQuranReaderPath(String path)`. In `app_router.dart` delete the quran feature imports and the shell branch; spread `quranRoutes` above the shell. In `main_view.dart` drop `isQuranReader` entirely and keep `canPop: navigationShell.currentIndex == 0`. Remove `AppRoutes.quranView` (`/quran`) and `AppStrings.quranTab` plus `mainBottomNavTabs` entry 3 — the tab no longer exists.

- [ ] **Step 4: Create `HomeView`**

`Scaffold(body: CustomScrollView(slivers: [SliverSafeArea(bottom: false, sliver: SliverPadding(padding: AppSize.shp.copyWith(top: AppSize.stp), sliver: SliverToBoxAdapter(child: ConstrainedBox(maxWidth: contentMaxWidth, child: QuranReadingSection())))), SliverToBoxAdapter(child: AppGap.h(AppSize.sbp))]))`. Point the home branch builder at `const HomeView()`.

- [ ] **Step 5: Run tests and verify**

Run: `flutter test test/features/quran/presentation/views/quran_home_view_test.dart && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 6: Commit**

`git commit -m "refactor(quran): move landing actions to home and unlink the tab"`

### Task 2: Extract the reading section widget and fix tap targets, font tokens, factory methods

**Files:**
- Create: `lib/features/quran/presentation/widgets/quran_reading_section.dart`
- Modify: `lib/features/quran/presentation/views/quran_view.dart` (only `_QuranTopBarAction` and comments)
- Test: `test/features/quran/presentation/widgets/quran_reading_section_test.dart`

**Interfaces:**
- Consumes: `AppStrings.quranReadingTitle`, `AppStrings.quranStartReading`, `AppRoutes.quranReaderView` (Task 1).
- Produces: `QuranReadingSection` (`StatelessWidget`, const constructor), `_QuickActionItemWidget` (private, in the widget file).

- [ ] **Step 1: Write the failing test**

Assert the section renders the four labels from `AppStrings`, and that each pressable has an unscaled hit width `>= AppConstants.minTapTarget` at a 320 px viewport.

- [ ] **Step 2: Run it to verify it fails**

Run: `flutter test test/features/quran/presentation/widgets/quran_reading_section_test.dart`
Expected: FAIL — widget does not exist.

- [ ] **Step 3: Extract and rebuild**

Move the header + toolbar + four actions into `QuranReadingSection` using `CustomScrollView`-compatible box content. Replace `_quickActionItem()`/`_quickActionItems()` with private `_QuickActionItemWidget` classes. Give the pressable an inner `ConstrainedBox(minWidth: max(AppSize.w88, AppConstants.minTapTarget))` **inside** `AppPressable`; delete the outer tight `SizedBox` and every `minWidth: 0` override (I6, M4). For the reader top bar, apply the same nesting fix to `_QuranTopBarAction`. Replace `9` and `AppSize.f11 * .9` with `AppSize.f11` (add one `AppSize.f10` token only if the design truly needs it) (I7). Shorten the two long comments to `// Library controls hidden` and `// Initialize once` (M5).

- [ ] **Step 4: Run tests and verify**

Run: `flutter test test/features/quran/presentation/widgets/quran_reading_section_test.dart && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 5: Commit**

`git commit -m "refactor(quran): extract reading section and fix tap targets"`

### Task 3: Isolate loading and error states, fix the sliver scroll defect

**Files:**
- Create: `lib/features/quran/presentation/widgets/quran_loading_widget.dart`
- Create: `lib/features/quran/presentation/widgets/quran_error_widget.dart`
- Modify: `lib/features/quran/presentation/views/quran_view.dart`
- Test: `test/features/quran/presentation/widgets/quran_states_test.dart`

**Interfaces:**
- Consumes: `QuranState` variants (existing), `AppErrorView.fillHeight` (existing), `test/helpers/scroll_assertions.dart` `expectNoExtraScroll` (existing).
- Produces: `QuranLoadingWidget` (`StatelessWidget`), `QuranErrorWidget` (`StatelessWidget`, requires `String message`, `VoidCallback onRetry`, `double? fillHeight`).

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('error state does not scroll when its content fits', (tester) async { ... });
testWidgets('loading state shows a skeleton shaped like the reader', (tester) async { ... });
```
Run the scroll assertion in the four configurations from `docs/ui/05_scroll.md` §5, plus a positive tall-content test asserting `extentAfter > 0`.

- [ ] **Step 2: Run them to verify they fail**

Run: `flutter test test/features/quran/presentation/widgets/quran_states_test.dart`
Expected: FAIL — widgets do not exist / extent is non-zero.

- [ ] **Step 3: Implement the widgets**

`QuranLoadingWidget` uses `Skeletonizer` over a reader-shaped placeholder (top bar + page) — no raw `CircularProgressIndicator`. `QuranErrorWidget` wraps `AppErrorView(fillHeight: fillHeight, ...)`. In `_QuranViewContent`, wrap the error branch in `SliverLayoutBuilder` and pass `sliverConstraints.remainingPaintExtent` as `fillHeight` (C2, I3). Keep every branch returning a sliver.

- [ ] **Step 4: Run tests and verify**

Run: `flutter test test/features/quran/presentation/widgets/quran_states_test.dart && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 5: Commit**

`git commit -m "fix(quran): isolate reader states and stop error state scrolling"`

### Task 4: Fix overlay theming and replace raw SnackBars

**Files:**
- Modify: `lib/features/quran/presentation/views/quran_view.dart`
- Test: `test/features/quran/presentation/views/quran_view_test.dart`

**Interfaces:**
- Consumes: `AppToast.show` (`lib/core/widgets/overlays/app_toast.dart`), `DownloadFontsDialogStyle` (quran_library).
- Produces: no new public API.

- [ ] **Step 1: Write the failing tests**

`fonts dialog follows theme changes while open` and `permission errors are shown with AppToast, never a raw SnackBar`.

- [ ] **Step 2: Run them to verify they fail**

Run: `flutter test test/features/quran/presentation/views/quran_view_test.dart`
Expected: FAIL — `SnackBar` still present; style captured outside the builder.

- [ ] **Step 3: Implement**

Move `DownloadFontsDialogStyle.defaults(...)` inside `showDialog`'s `builder`, resolve it from `dialogContext`, and set the dialog background through `dialogContext.color.secondaryScaffoldBackgroundColor` (I4). Replace both `ScaffoldMessenger...showSnackBar(SnackBar(...))` sites with `AppToast.show(context, message, type: AppToastType.error)` (I5). Shorten any remaining long comments (M5).

- [ ] **Step 4: Run tests and verify**

Run: `flutter test test/features/quran/presentation/views/quran_view_test.dart && flutter analyze`
Expected: PASS / `No issues found!`

- [ ] **Step 5: Commit**

`git commit -m "fix(quran): resolve dialog colors in builder and use AppToast"`

### Task 5: Unit coverage for the domain and cubit layers

**Files:**
- Create: `test/features/quran/domain/use_cases/initialize_quran_use_case_test.dart`
- Create: `test/features/quran/presentation/cubits/quran/quran_cubit_test.dart`
- Create: `test/features/quran/presentation/cubits/quran/quran_state_test.dart`

**Interfaces:**
- Consumes: `InitializeQuranUseCase`, `QuranCubit`, `QuranState` variants, `Result<T>`.
- Produces: no new public API.

- [ ] **Step 1: Write failing tests**

Cover: use case success returns `Success<void>`; failure returns `FailureResult` with `AppStrings.quranInitError`; cubit emits `QuranInitial → QuranLoading → QuranReady`; cubit emits `QuranFailed` on failure; `retry()` re-runs initialization; a closed cubit emits nothing after `await`; all four state variants are distinct and `QuranFailed` keeps its message.

- [ ] **Step 2: Run them to verify they fail as written**

Run: `flutter test test/features/quran/domain test/features/quran/presentation/cubits`
Expected: tests pass against existing code — this task adds coverage, not behavior. If any test fails, fix the test or report a real defect before proceeding.

- [ ] **Step 3: Commit**

`git commit -m "test(quran): cover use case, cubit and states"`

### Task 6: Widget + integration coverage for the complete flow

**Files:**
- Create: `test/features/quran/presentation/views/quran_view_test.dart`
- Create: `integration_test/quran_flow_test.dart`

**Interfaces:**
- Consumes: `HomeView`, `quranRoutes`, `QuranReadingSection`, `QuranView`, `expectNoExtraScroll`.
- Produces: no new public API.

- [ ] **Step 1: Write failing tests**

Widget: Home renders the reading section; tapping «ابدأ قراءة» pushes `/quran/reader`; each shortcut pushes with the right `QuranLibraryShortcut`; reader states switch on state type; scroll invariant for Home and each reader state. Integration: launch app → tap «ابدأ قراءة» → reader visible → Back → Home visible → tap «الفهرس» → matching sheet tab.

- [ ] **Step 2: Run them to verify they pass**

Run: `flutter test test/features/quran && flutter test integration_test/quran_flow_test.dart`
Expected: PASS (all audit fixes from Tasks 1–4 already in place).

- [ ] **Step 3: Commit**

`git commit -m "test(quran): add widget and integration flow coverage"`

### Task 7: Add the future-work notes to the spec

**Files:**
- Modify: `docs/features/quran/spec.md`

**Interfaces:**
- Consumes: nothing.
- Produces: no code API.

- [ ] **Step 1: Add a `## Future Work` section**

Add, verbatim intent: "A dedicated **tasmee' plan** will be drafted before expanding tasmee' behavior, and a dedicated **khatmat plan** will be drafted before adding khatmat tracking. Both are out of scope for this spec and will get their own specs when the developer approves them." Also fix M2 («بحث» → «البحث») and M3 (Goal: "start-reading button", not "continue-reading button") in the same edit.

- [ ] **Step 2: Verify**

Run: `git diff -- docs/features/quran/spec.md`
Expected: only the noted lines changed.

- [ ] **Step 3: Commit**

`git commit -m "docs(quran): record future tasmee and khatmat plans"`

### Task 8: Ask the developer for screenshots

**Files:**
- Modify: `docs/features/quran/README.md`

**Interfaces:**
- Consumes: the running app on the developer's device.
- Produces: no code API.

- [ ] **Step 1: Request exactly this list from the developer**

```
screenshots/quran/home_reading_section_light.png
screenshots/quran/home_reading_section_dark.png
screenshots/quran/quran_reader_top_bar_light.png
screenshots/quran/quran_reader_top_bar_dark.png
screenshots/quran/quran_reader_loading_light.png
screenshots/quran/quran_reader_loading_dark.png
screenshots/quran/quran_reader_error_light.png
screenshots/quran/quran_reader_error_dark.png
screenshots/quran/quran_microphone_permission_light.png
screenshots/quran/quran_microphone_permission_dark.png
screenshots/quran/quran_microphone_denied_light.png
screenshots/quran/quran_microphone_denied_dark.png
screenshots/quran/quran_fonts_dialog_light.png
screenshots/quran/quran_fonts_dialog_dark.png
screenshots/quran/quran_index_sheet_light.png
screenshots/quran/quran_index_sheet_dark.png
screenshots/quran/quran_search_sheet_light.png
screenshots/quran/quran_search_sheet_dark.png
screenshots/quran/quran_bookmarks_sheet_light.png
screenshots/quran/quran_bookmarks_sheet_dark.png
```
Stale files from the old tab must be deleted, not kept beside the new ones.

- [ ] **Step 2: Verify the files arrived**

Run: `Get-ChildItem screenshots/quran`
Expected: 20 files, all matching the list; no stale images.

- [ ] **Step 3: Arrange and reference**

Link every file under `## Screenshots` in `docs/features/quran/README.md` and add a Quran screenshot entry to the root `README.md`. Commit the images and docs together.

### Task 9: Close the feature as Stable

**Files:**
- Modify: `docs/features/quran/README.md`
- Modify: `docs/features/quran/spec.md`
- Modify: `docs/features/README.md`

**Interfaces:**
- Consumes: Tasks 1–8 complete, all 16 audit items resolved, developer confirmation that the feature is in production.
- Produces: no code API.

- [ ] **Step 1: Confirm with the developer** that the feature is in production. Do not infer this from code.

- [ ] **Step 2: Run the full gates**

Run: `flutter analyze && flutter test && flutter test integration_test`
Expected: `No issues found!`, all tests pass.

- [ ] **Step 3: Close the docs**

Set README `Status: Stable`, `Last reviewed: <date>`; add all spec requirements to README Purpose & Scope / Decisions / Edge Cases; set spec status to `Production (confirmed YYYY-MM-DD)`; **never delete `spec.md`**. Update the feature index row from `In development` to `Stable`.

- [ ] **Step 4: Commit**

`git commit -m "docs(quran): mark feature stable after verification"`

## Execution Order

Task 1 → 2 → 3 → 4 → 5 → 6 → 7 → (Task 8 waits on the developer's screenshots) → 9.

Tasks 5 and 6 can start after Task 4; Task 7 and Task 8 are independent of each other. Task 9 must be last and requires explicit developer confirmation.

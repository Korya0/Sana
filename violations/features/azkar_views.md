# azkar views violations

- Owner: `azkar-cubits-views`
- Scope: lib/features/azkar/presentation/views (6 files, 1,453 lines), test/features/azkar/presentation/views (7 files, 3,717 lines)
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Pass 2 applied 2026-12-11: 6 citations corrected in place, no row added or removed. Counts below are reconciled with the rows.
- Rule index, severity key and row format: `violations/README.md`
- Status: audited line by line, 2026-12-11

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 4 |
| minor | 5 |
| nit | 5 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| AZK-VW-001 | `views/zikr_list_view.dart:172,214` | `AGENTS-3, ARCH-DI-4` | major | The view resolves `sl<AzkarRemindersCubit>()` twice, once to call `..load()` inside a tap handler and once inside `BlocProvider.value`. Resolution is allowed only in `core/di/`, route builders and `BlocProvider.create` | Pass the cubit down from the router/DI wiring, or read it from a provider created above; `BlocProvider.value` with a `sl` lookup is not one of the three sites |
| AZK-VW-002 | `views/custom_azkar_form_view.dart:107-109` | `AGENTS-3, ARCH-DIR` | major | `_loadExistingNames` calls `sl<GetCustomCategoriesUseCase>()()` and `sl<GetAzkarCategoriesUseCase>()()` from `initState`. A view resolving use cases is both a forbidden GetIt site and a layer skip past the cubit that already owns this data | Let `CustomAzkarCubit` expose the taken-name set (it already builds one in `saveCustomCategory`) and read it from state |
| AZK-VW-003 | `views/custom_azkar_form_view.dart:229-240`, `:226`, `:79-90`, `views/zikr_form_view.dart:52-82,124-144` | `AGENTS-1` | major | Widgets hold business logic: both form views build the entity (id generation, `DateTime.now()`, whitespace normalization) and re-run the whole validator chain outside the form (`_validateName`, `_isValid`). The duplicate-name rule and the validator order are then implemented a second time in `CustomAzkarCubit.saveCustomCategory` and `TasbeehCubit._validateText` | Move construction and validation into the cubit (or a feature validator the view only calls), and let the view pass raw controller text |
| AZK-VW-004 | `views/zikr_form_view.dart:19-29`, `views/custom_azkar_form_view.dart:36` | `ARCH-ROUTER` | major | `ZikrFormViewArgs` is declared inside a view file, and `custom_azkar_form_view.dart` imports `views/zikr_form_view.dart` to reach it. architecture.md:65 says args live in their own file and views never import other views | Move `ZikrFormViewArgs` to its own file under `core/router/` (or a feature route-args file) and import that |
| AZK-VW-008 | `views/tasbeeh_view.dart:219-243` | `UI-OVERFLOW` | nit | The empty state puts a content-sized `TasbeehCard` inside `SizedBox(height: fillHeight)` under `Center`, inside a scroll view that cannot scroll. If the card is taller than the remaining extent at 320x640 the child overflows with no way to scroll, which is the fixed-height-container case ui.md:57 rules out | Give the card a scrollable or a min-height container that can grow, and keep the fill height only for the state views |
| AZK-VW-009 | `views/zikr_list_view.dart:82` | `UI-WIDGETS` | minor | Exit uses raw `Navigator.of(context).pop()` while the same file pops with `context.popOnce()` at lines 133 and 308; ui.md:32 asks for `popOnce` so a double tap cannot pop twice | Use `context.popOnce()` in `_handleExit` too |
| AZK-VW-010 | `views/zikr_list_view.dart:96-99`, `views/custom_azkar_form_view.dart:148-166` | `ARCH-ROUTER` | minor | Route navigation passes whole objects and closures through `extra`: a built `CustomCategoryEntity` to the form, and `ZikrFormViewArgs` carrying `generateNextId` and an `onSave` callback. architecture.md:65 says pass IDs, not whole objects, and callback-carrying args cannot survive a deep link or a route restore | Pass the category key/id and read the rest from the cubit; return the result through the route result instead of an `onSave` closure |
| AZK-VW-011 | `views/custom_azkar_form_view.dart:261-393`, `views/zikr_list_view.dart:250-383` | `STYLE-SIZE` | minor | Both `build()` methods are about 132 lines against the ~80 target, and both files are 393 and 383 lines against ~300 (code-style.md:101) | Extract the header block, the body column and the providers into widget classes or private `_Noun` widgets |
| AZK-VW-012 | `views/zikr_form_view.dart:125`, `views/custom_azkar_form_view.dart:226` | `STYLE-SIZE` | nit | `_formKey.currentState!.validate()` asserts non-null without a proof next to it | Use a null-aware guard (`final form = _formKey.currentState; if (form == null) return;`) |
| AZK-VW-013 | `views/custom_azkar_form_view.dart:334-355` | `UI-OVERFLOW` | nit | The hint `Row` sits inside a `Row` without `mainAxisSize: MainAxisSize.min`. It is bounded by its `Expanded` parent so it cannot overflow today, but the overflow table asks for the guard | Add `mainAxisSize: MainAxisSize.min` |
| AZK-VW-014 | `views/zikr_list_view.dart:17-18,30`, `views/custom_azkar_list_view.dart:10-11,18`, `views/custom_azkar_form_view.dart:167-168,175,177-182,186`, `views/tasbeeh_view.dart:11-12` | `STYLE-IMPORT` | nit | Import blocks are not sorted: `slivers/...` before `layout/...`, `app_durations.dart` appended after feature imports, `domain/extensions` above `domain/entities`. `directives_ordering` is not enforced by analyze (README "Known distorter") | Sort each block |
| AZK-VW-015 | `views/tasbeeh_view.dart:167,170,206` | `STYLE-SIZE` | nit | `void _noop() {}` exists only to fill the required `onChangeTasbeeh` and `onCount` callbacks of the empty-state card; the initial state never calls either (the header tap goes to `onCreateTasbeeh`) | Make those two callbacks nullable in `TasbeehCard`, or give the initial state its own card widget |
| AZK-VW-016 | `test/.../views/tasbeeh_view_test.dart`, `test/.../views/azkar_tasbeeh_home_view_test.dart` | `TEST-WHAT` | minor | The tasbeeh view test covers loaded, empty, error and long-content but never the loading/skeleton state, and the home view test covers no loading, empty or error state of the azkar section; testing.md:6 asks for every view state | Add one test per missing state, asserting the skeleton or the state view and its retry |
| AZK-VW-017 | `test/.../views/azkar_tasbeeh_home_view_test.dart:120-163` | `TEST-SCROLL` | minor | The home view test hand-rolls a grid-only extent check instead of the shared `expectNoExtraScroll`, and its tall-content case asserts `extentAfter > 0` on a scroll position whose physics forbid scrolling, so it reports overflow as a pass rather than a failure (see `AZK-WT-002` in `azkar_widgets_tasbeeh.md`) | Use `expectNoExtraScroll` for the fitting viewports and, for the tall case, assert that a drag actually moves the position before treating it as the positive case |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `views/zikr_list_view.dart:226-248`, `test/.../views/zikr_list_view_interactions_test.dart:264`, `test/.../views/zikr_list_view_test.dart:96` | `TEST-1` | Volume counting the first incomplete zikr while a manually selected zikr is on screen looks like a defect, but D-023 (`docs/modules/features/azkar/decisions.md:150-151`) decides exactly that ("Count the first incomplete reading zikr and the selected tasbeeh item"), and the README repeats it. The tests encode the decision, not a bug. Phase 3 may still call the inconsistency out |
| `views/zikr_list_view.dart:319`, `views/tasbeeh_view.dart:188` | `UI-LAYOUT` | `NeverScrollableScrollPhysics` here is paired with `expectNoExtraScroll` in the tests and with a designed inner scroll area, which is the documented "fitting screen must not scroll" pattern; the home view (`AZK-WT-002`) is the one without that guarantee |
| `views/tasbeeh_view.dart:204-263`, `views/custom_azkar_list_view.dart:63-107`, `views/zikr_list_view.dart:362` | `UI-LAYOUT` | `SliverLayoutBuilder.remainingPaintExtent` is read at the sliver level and passed down; no `LayoutBuilder` sits inside `SliverFillRemaining` |
| `views/*.dart` | `UI-1, UI-11, UI-12, UI-13` | No raw `Color`, `Colors.*`, `Icons.*`, font size, magic padding or radius anywhere in the six views; icons come from `AppIcons`, spacing from `AppSize`/`AppGap`, gutters from `shp`/`stp`, and no `AppSize` token is used in a const context |
| `views/*.dart` | `UI-SAFE, AGENTS-5` | No `SafeArea` around a scrollable; the home view uses `SliverSafeArea(bottom: false)` and every view uses `AppScreenBottomInset` for the fixed bottom edge |
| `views/*.dart` | `PROJ-OVR-1, UI-L10N` | Every user-visible string comes from `AppStrings`; no Arabic literal in the six views. The only non-`AppStrings` text shown is `failure.message` from the state, whose root cause is listed as AZK-CB-001 in `features/azkar_cubits.md` |
| `views/*.dart` | `UI-WIDGETS` | No `_buildX()` helper methods, no `part`/`export`, no `ListView`/`GridView`/`SingleChildScrollView`, no `SnackBar`, no `GestureDetector`/`InkWell`; state views come from `AppStateView`, overlays from `AppBottomSheet`/`AppDialog` wrappers |
| `views/custom_azkar_form_view.dart:433-535`, `views/zikr_form_view.dart:157-249` | `PROJ-OVR-4` | Slivers only, as the override requires |
| `views/*.dart` | `STYLE-COMMENT` | Comments say why and sit on full lines; no banners, no commented-out code |
| `views/*.dart` | `PERF-2, PERF-9` | No controller, focus node, timer or subscription is created in `build()`; every one is created in `initState` or a field and disposed (`_completionTimer`, `_nameController`, `_isSaving`, the three text controllers, the 150 ms skeleton timer) |
| `views/zikr_list_view.dart:280-310` | `UI-OVERLAY` | The completion toast is driven by a `BlocListener` with `listenWhen` and a double-fire guard, and the pop happens once after a `mounted` check |
| `views/zikr_list_view.dart:304`, `views/custom_azkar_list_view.dart:126-149` | `PERF-13` | The 500 ms completion timer and the 150 ms skeleton delay are one-shot delays, both cancelled in `dispose`, and the first is documented in the feature README |
| `views/*.dart` | `STYLE-NAME` | `View` suffix everywhere, `_Noun` private widget classes (`_DelayedCustomAzkarListSkeleton`), no `Screen` suffix |
| `test/.../views/*_test.dart` | `TEST-2, TEST-3, TEST-7` | Hand-written fakes, no mocktail, no goldens, no skips, no real clock or storage; all six view tests run `meetsGuideline` for tap targets, labels and contrast, inject `Directionality.rtl`, and use 1.5 text scale as the stress value the override allows |
| `test/.../views/azkar_tasbeeh_home_view_test.dart:108-113` | `TEST-1` | The geometry assertion is token-exact (`closeTo(AppSize.p12, 1)`), which testing.md:23 explicitly permits |

## Notes for the next auditor

- `azkar-widgets-a`: `widgets/zikr_list/zikr_list_content.dart:77` indexes `azkar[currentIndex]` and crashes when `applyCategoryUpdate` stores an empty list (AZK-CB-006 in `features/azkar_cubits.md`); `widgets/azkar_tasbeeh_home/azkar/azkar_section.dart:92-100` is what makes the home sliver exceed the viewport in `AZK-WT-002`.
- `azkar-widgets-b`: `TasbeehCard` requires `onChangeTasbeeh` and `onCount` even for the initial state, which is what forces the `_noop` in AZK-VW-015.
- `docs/docs_features.md`: the `[x]` on `spec.md:222` ("0 files without tests") is recorded as a `doc` row in `features/azkar_cubits.md`; it is not repeated here.
- Phase 3 candidates, not rule breaches: restore finishes with no success feedback while delete toasts (`views/zikr_list_view.dart:143-166` vs `106-141`); the reading-settings entry is a `more` icon on two screens with different sheet contents; the empty tasbeeh state offers creation while the empty custom-azkar list offers it from both the app bar and the body.

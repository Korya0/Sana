# Test conventions violations

- Owner: `tests-docs-config`
- Scope: `test/**` cross-cutting: mirroring, naming, skipped or TODO tests, GetIt reset, scroll assertions, determinism, `test/helpers`
- Size: 194 `*_test.dart` files (1,119 `test`/`testWidgets` blocks) and 2 helper files
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

Second pass (2026-12-11): an independent reviewer's delta was verified against the code and applied. Added `TST-011` to `TST-013`; widened `TST-008` with a third suite that skips the contrast guideline.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 11 |
| nit | 2 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| TST-001 | `test/core/widgets/inputs/app_text_field_test.dart:10`, `test/core/services/notifications/key_value_notification_store_test.dart:35`, `test/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit_test.dart:14`, `test/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit_test.dart:151`, `test/features/salawat_repeat/presentation/salawat_repeat_cubit_test.dart:150` (+119 more) | `TEST-4` | minor | 124 of 194 test files declare every test at top level with no `group` at all, so the "one group per class" structure the standard asks for is absent across most of the suite | Wrap each file's tests in one `group` named after the class under test |
| TST-002 | `test/core/router/views/settings_view_test.dart:18`, `lib/core/router/views/settings_view.dart:20` | `TEST-SCROLL` | minor | `SettingsView` builds a `CustomScrollView`, but its widget test never asserts a scroll extent, so the no-unnecessary-scrolling rule is untested for the settings screen | Add `expectNoExtraScroll` at 400x900 and 320x640 plus one tall-content case |
| TST-003 | `test/features/qibla/presentation/views/qibla_view_test.dart:172` | `TEST-SCROLL` | minor | The 600 wide Qibla "fits" configuration exists but only asserts `takeException()`, never `expectNoExtraScroll`, so the fourth required viewport checks nothing about scroll | Run `expectNoExtraScroll` inside that loop |
| TST-004 | `test/features/azkar/presentation/views/custom_azkar_list_view_test.dart:300` | `TEST-SCROLL` | minor | The custom azkar list suite pins one viewport (400x900) and never runs the 320x640 floor, although the screen is a sliver list with an empty and an error state | Parameterise the pump helper over both sizes |
| TST-005 | `test/features/azkar/presentation/views/tasbeeh_view_test.dart:55`, `test/features/azkar/presentation/views/zikr_list_view_interactions_test.dart:71`, `test/features/azkar/presentation/views/custom_azkar_list_view_test.dart:61` | `TEST-SCROLL` | minor | These suites only assert `extentAfter == 0`; none keeps a tall-content case asserting `extentAfter > 0`, so legitimate scrolling could be "fixed" away without a failing test | Keep one overflowing case per screen |
| TST-006 | `test/features/qibla/presentation/cubits/qibla/qibla_cubit_test.dart:364`, `test/features/qibla/presentation/cubits/qibla/qibla_cubit_test.dart:455`, `test/features/quran/domain/use_cases/initialize_quran_use_case_test.dart:29`, `test/features/qibla/data/data_sources/compass_local_data_source_impl_test.dart:34` | `TEST-3` | minor | Ordering of async work is produced by wall-clock waits (`Future.delayed` of 1 ms and 10 ms) and sensor events are stamped with `DateTime.now()`, so the outcome depends on machine timing rather than a controlled sequence | Complete the fakes' futures from a `Completer` and pass fixed timestamps |
| TST-007 | `test/helpers/fake_volume_buttons_service.dart:1` | `TEST-4`, `TEST-PAT-LAYOUT` | nit | A shared fake sits in `test/helpers/` under a `fake_*` name; shared builders and fakes are supposed to be `*_harness.dart` | Rename it to a `*_harness.dart` file or move it beside its single consumer |
| TST-008 | `test/features/qibla/presentation/views/qibla_view_test.dart:49`, `test/features/quran/presentation/views/quran_view_test.dart:181`, `test/features/quran/presentation/widgets/quran_help/quran_help_dialog_test.dart:153` | `TEST-7` | minor | These three suites check the tap-target and label guidelines but skip `textContrastGuideline`, leaving contrast unverified on the two screens with the most custom painting and the most overlay text, and on the help dialog, the one overlay that paints text on a tinted surface | Add the contrast guideline to the same tests |
| TST-009 | `test/features/salawat_repeat/presentation/salawat_repeat_view_test.dart:573`, `test/features/salawat_repeat/presentation/salawat_repeat_view_test.dart:599` | `TEST-SCROLL` | nit | Fit is asserted against raw viewport numbers (`lessThanOrEqualTo(900)`, `lessThanOrEqualTo(900.5)`) instead of the pumped size or `closeTo` | Compare against `size.height` or wrap the value in `closeTo` |
| TST-010 | `integration_test/` (absent) | `TEST-WHAT` | minor | The critical-journey layer of the test strategy does not exist in the repository; `docs/backlog.md` records the rebuild as deferred | Recorded once here; do not repeat it per feature |
| TST-011 | `test/core/router/views/home_view_test.dart:113-135` | `TEST-SCROLL` | minor | The home suite's only tall-content case pumps a bare `MaterialApp` with a synthetic `SizedBox(height: AppSize.h150 * 27)` instead of the real screen, so it proves the assertion mechanism and not that the assertion catches `HomeView`; the helper half of the same suite (a private `_expectRouteNoScroll` instead of the shared `expectNoExtraScroll`) is `RTD-019` | Pump `HomeView` with taller content so the positive case guards the screen it names |
| TST-012 | `test/core/router/views/settings_view_test.dart:18-63` | `TEST-7` | minor | The settings suite runs no accessibility guideline at all, although the screen it drives is one `AppPressable` row plus a dropdown and the test hand-checks `isButton` from the semantics tree | Add `androidTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline` to the pumped screen |
| TST-013 | `test/` (all widget suites) | `TEST-PAT-WIDGET` | minor | No widget test sets `localizationsDelegates`, `supportedLocales` or a `Locale`, although `lib/sana_app.dart:40-46` pins `locale: ar` with the flutter_localizations delegates; the suites wrap views in a bare `MaterialApp` and some add a hand-made `Directionality(rtl)` (for example `home_view_test.dart:49-59`), so the RTL locale the app ships is never the one under test and Material strings inside sheets and dialogs resolve in English | Build one shared harness that mounts `MaterialApp` with the app's locale and delegates, and pump the views through it |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `test/**` | `TEST-6` | No skipped, TODO or disabled test exists: `skip:`, `skipTest`, `@Skip`, `markTestSkipped`, `TODO` and `FIXME` all return nothing across `test/` |
| 12 files touching the container | `TEST-8` | Every file that registers into GetIt resets it (`tearDown(() async => sl.reset())` or `container.reset()`); `qibla_view_test.dart:392` and `quran_view_test.dart:36` unregister the exact type they registered in `addTearDown`, which isolates the same registration |
| `test/core/widgets/{cards,dividers,interaction,text}/` | `TEST-4` | These folders do not copy the `lib/` paths, but each file maps to a real subject (`app_inset_card.dart`, `app_divider.dart`, `app_pressable.dart`, `app_marquee_text.dart`), which is what ground rule 5 asks for |
| `test/core/services/app_icon/app_icon_variant_resolver_test.dart` | `TEST-4` | The subject `AppIconVariantResolver` exists as a class in `app_icon_service.dart`; only the file-per-class naming differs |
| `test/**` | `TEST-2` | No `mocktail`, `mockito` or `Mock(` anywhere; repositories, data sources and platform adapters are hand-written fakes |
| `test/features/azkar/presentation/widgets/double_tap_guard_test.dart` | `TEST-4` | Despite its name it drives the real sheets and `ZikrFormView`, not a local double |
| Azkar and Tasbeeh view suites | `TEST-SCROLL` | The 320x640, 400x900 and 800x1200 matrix is present (`tasbeeh_view_test.dart:363`, `azkar_tasbeeh_home_view_test.dart:167`, `custom_azkar_form_view_test.dart:564`), and salawat runs five sizes at scales 1, 1.3 and 2 (`salawat_repeat_view_test.dart:666`) |
| `test/**` | `TEST-3` | No `dart:io`, `Hive.init`, `HttpClient` or network access; `Future.delayed(writeDelay)` in the store and data-source fakes is an injected slow write, not a real sleep |
| `test/helpers/scroll_assertions.dart` | `TEST-SCROLL` | The shared helper exists, checks every `ScrollableState` and fails when none is present, exactly as the standard describes |

## Notes for the next auditor

- TST-002 is only the missing scroll assertion; the two behaviour tests in `settings_view_test.dart` are sound.
- The two `widget_test_harness.dart` files (`test/features/azkar/presentation/widgets/`, `test/features/qibla/presentation/widgets/`) are per-feature and correctly named; `test/helpers/` is the only shared location.
- If `integration_test/` returns, TST-010 disappears and the `[x]` claims in the specs become checkable (see `docs/docs_features.md` DFT-010 and DFT-017, and `docs/docs_services.md` DSV-006 and DSV-012).

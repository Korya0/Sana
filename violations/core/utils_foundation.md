# Violations — core: utils, error, app_cubit, main, sana_app

Phase 1 (rules audit). Base commit `375022d33446b48446f8790e369be9b108782761`, branch `final/refactor`.

Scope: `lib/core/utils/**`, `lib/core/error/**`, `lib/core/app_cubit/**`, `lib/main.dart`, `lib/sana_app.dart`, and their tests under `test/core/utils/**` and `test/core/app_cubit/**`. Every file in scope was read in full. No code was changed.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 5 |
| minor | 13 |
| nit | 9 |
| doc | 0 |
| **total** | **27** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| UTL-001 | `lib/core/error/failure.dart:4` | `ARCH-ERR` | major | `Failure`'s only payload is `message`, and every call site fills it with `AppStrings` user text (41 sites of `Failure(message: AppStrings.…)`, e.g. `notification_service.dart:68`, `location_service_impl.dart:34`). The data layer therefore chooses the copy the view shows, which the rule forbids: states carry a failure or a code, and views map it. | Carry a failure code or enum on `Failure` and resolve the Arabic text in the view. |
| UTL-002 | `lib/core/utils/context_extension.dart:31-36` | `UI-WIDGETS` | major | `popOnce` does not do what its comment says: when `ModalRoute.of` returns null it pops anyway, and there is no `canPop` guard, so a stray call can pop the route beneath or assert on an empty stack. The helper is the one every double-tap guard relies on. | Pop only when the route exists, is current, and the navigator can pop. |
| UTL-003 | `lib/core/utils/context_extension.dart:7`, `:47-53` | `STYLE-ORG` | minor | `AppSizeClass` and the `sizeClass` getter have no reader anywhere in `lib/` or `test/`. They are also the breakpoint layout `PROJ-OVR-5` says is not built, and the enum adds a fourth class (`large`) where `project.md` defines three. | Delete both; keep the `bp*` tokens. |
| UTL-004 | `lib/core/utils/context_extension.dart:11` vs `lib/core/theme/extensions/assets_extension.dart:15` | `STYLE-ORG` | minor | The brightness check is written twice: `context.isDark` exists and `AppImages` rebuilds the same expression from `Theme.of`. | Delete the duplicate with THM-013, or route it through `context.isDark`. |
| UTL-005 | `lib/core/utils/app_bloc_observer.dart:21` | `STYLE-KEYS`, `ARCH-DIR` | minor | A core file compares `bloc.runtimeType.toString()` against the raw literal `'QiblaCubit'`, so `core/` knows a feature by its type name and the guard breaks silently on a rename. The noise it suppresses is the high-frequency cubit's own job. | Remove the special case; make `QiblaCubit` skip same-type emits, or key it off a marker interface. |
| UTL-006 | `lib/core/utils/app_bloc_observer.dart:7` | `PERF-1` | nit | `final AppLogger logger = const AppLogger()` is an instance field on a const class; it is a constant and can be static. | `static const`. |
| UTL-007 | `lib/core/utils/app_logger.dart:68-76` | `STYLE-LOG` | major | `error()` and `warning()` hard-code `report: true`, so a caller cannot pass `report: false` for an expected or handled failure, which is the split the rule requires. Every handled error is reported as if unexpected. | Expose a `report` flag on both methods and pass false at handled sites. |
| UTL-008 | `lib/core/utils/app_logger.dart:3`, `:12`, `:80` | `STYLE-NAME` | minor | The crash sink is `AppLoggerSink`/`NoopAppLoggerSink`, not the `ErrorReporter` the rule names, and the level travels as a raw string (`'ERROR'`, `'WARNING'`, `'CUBIT'`, …) with no type, so a typo is a silent new level. | Rename the sink to `ErrorReporter` and make the level an enum. |
| UTL-009 | `lib/core/utils/app_haptics.dart:7` | `STYLE-NAME` | minor | `lightImpact()` calls `HapticFeedback.vibrate()`, a generic vibration, not a light impact; the name promises what the body does not do. | Call `HapticFeedback.lightImpact()`, or rename to what it does. |
| UTL-010 | `lib/core/utils/app_haptics.dart:9-13` | `STYLE-ASYNC` | nit | `doubleTapImpact` awaits a 200 ms `Future.delayed` that cannot be cancelled, so every caller is held for the gap and a disposed widget still gets the second vibration. | Fire the second tap from a cancellable timer or `unawaited`. |
| UTL-011 | `lib/core/utils/angle_utils.dart:1`, `app_haptics.dart:4`, `weekday_utils.dart:3`, `app_validators.dart:4`, `lib/core/di/app_initializer.dart:12` | `STYLE-NAME-REST` | nit | Five pure behaviour helpers are plain classes with a private constructor. The rule reserves that shape for constant holders and wants `abstract final class` for behaviour namespaces. | `abstract final class` for all five. |
| UTL-012 | `lib/core/utils/app_id_generator.dart:7-31` | `STYLE-ORG` | minor | The monotonic-clock bump and the collision loop are written twice, once in `next` and once in `nextInt`, with slightly different orderings (one bumps `_lastMicros` first, the other last). | One private `_uniqueMicros(Set)` used by both. |
| UTL-013 | `lib/core/utils/app_validators.dart:29-33` | `STYLE-ORG` | minor | `digitsOnlyInputFormatters` and `tasbeehCountInputFormatters` are the same expression, one an alias of the other, and a test pins the alias in place. | Keep one getter. |
| UTL-014 | `lib/core/utils/app_validators.dart:113` | `STYLE-SIZE` | nit | `maxError ?? greaterThanZeroError` shows the "must be greater than zero" message for an over-max value whenever `maxError` is omitted, so a caller can get a wrong message with no error. | Require `maxError` whenever `max` is passed. |
| UTL-015 | `lib/core/utils/weekday_utils.dart:7-16` | `STYLE-MODERN` | nit | The `_` arm maps every out-of-range weekday to Monday, hiding a caller bug behind plausible copy; the test pins that fallback. | Return a nullable label, or assert the 1–7 range. |
| UTL-016 | `lib/core/app_cubit/theme/theme_cubit.dart:16`, `:44-53` | `ARCH-DIR`, `STYLE-LOG` | major | The cubit depends on the concrete `HiveKeyValueStore` (the `AppKeyValueStore` contract exists and is registered beside it) and logs the storage failure itself at `:47`. A cubit holding the storage technology and logging means the data boundary is gone. | Inject `AppKeyValueStore` and let the store or a small repository convert, log and return a `Result`. |
| UTL-017 | `lib/core/app_cubit/theme/theme_cubit.dart:25-34` | `ARCH-ERR` | minor | `loadSavedTheme` reads storage with no error handling while `changeTheme` catches, so an unreadable box throws straight out of the DI factory that calls it. | Handle the read the way `changeTheme` handles the write, and keep `ThemeInitial` on failure. |
| UTL-018 | `lib/core/app_cubit/theme/theme_cubit.dart:19-22` vs `lib/sana_app.dart:34-37` | `STYLE-ORG` | minor | The state-to-`ThemeMode` mapping is written twice, once as `currentMode` and once inline in the app builder, so a new state variant must be added in two places. | Put the mode on `ThemeState` and read it in both places. |
| UTL-019 | `lib/main.dart:14`, `:25` | `ARCH-DI-4` | minor | `sl` is resolved in `main()`, outside the injector, route builders and `BlocProvider.create`, for both error handlers. | Install the handlers inside `AppInitializer` after DI, or record this fourth site in `architecture.md`. |
| UTL-020 | `lib/main.dart:36` | `PERF-12` | major | `main` awaits the whole initialization before `runApp`: Hive open, notification setup, a full reschedule and the Quran use case all finish before the first frame, so the app shows nothing while they run. | Render first and run the async setup behind a loading state. |
| UTL-021 | `lib/main.dart:10` | `STYLE-SIZE` | nit | `void main() async` returns a `Future` nobody awaits, so a throw after the first `await` becomes an unhandled async error. | `Future<void> main()`. |
| UTL-022 | `test/core/app_cubit/theme/theme_cubit_test.dart:35-48` | `TEST-1` | minor | The test asserts the cubit logs `'ThemeCubit: changeTheme failed'`, which pins the layer violation at UTL-016 as expected behaviour. | Assert the state stays `ThemeInitial`; drop the logger expectation once logging moves. |
| UTL-023 | `test/core/app_cubit/theme/theme_cubit_test.dart:12-33` | `TEST-4` | minor | No test covers an unknown stored value (the `_ => system` arm at `:31`) or writing `ThemeMode.system`. | Add both cases. |
| UTL-024 | `test/core/utils/`, `test/core/error/` | `TEST-4` | minor | No test exists for `result.dart`, `failure.dart`, `angle_utils.dart`, `app_haptics.dart`, `app_bloc_observer.dart`, `context_extension.dart`, `app_initializer.dart` or `sana_app.dart`; the last four hold the guards this file flags. | Add the missing tests, starting with `popOnce` and the observer's same-type guard. |
| UTL-025 | `test/core/utils/app_logger_test.dart:6-34` | `TEST-1` | nit | The suite never exercises the `report` decision, because there is no way to turn reporting off (UTL-007); it asserts only forwarding. | Add the handled-versus-unexpected case with the flag. |
| UTL-026 | `test/core/utils/app_id_generator_test.dart:36-42` | `TEST-1` | nit | `greaterThan(100000)` asserts a bound no implementation could fail, rather than the property the name claims (an id above the ids a user could have typed). | Assert the ordering and the collision behaviour instead. |
| UTL-027 | `lib/core/app_cubit/theme/theme_cubit.dart:5-7`, `lib/sana_app.dart:9-14` | `STYLE-IMPORT` | nit | Imports are not in sorted order in both files (`hive_key_value_store` before `app_storage_keys`; `core/widgets/…` before `core/utils/…`). `directives_ordering` is not enabled, so analyze stays clean. | Sort the import blocks. |

## Dismissed

| Location | Rule | Why it is not a violation |
|---|---|---|
| `lib/core/error/result.dart:1-20` | `ARCH-ERR` | Sealed `Result<T>` with `Success`/`FailureResult`, const factories, no raw exception. |
| `lib/core/error/failure.dart:7-29` | `PROJ-DEC` | The six failure types are exactly the short set `project.md` pins. |
| `lib/core/app_cubit/theme/theme_state.dart:1-15` | `ARCH-CUBIT` | Sealed state, `final class` variants named for the real condition, no `State` suffix. |
| `lib/core/app_cubit/theme/theme_cubit.dart:55` | `AGENTS-4` | `isClosed` is checked before `emit` after the `await`. |
| `lib/core/utils/app_logger.dart:85-90` | `STYLE-LOG` | `debugPrint` appears only inside `AppLogger`, behind `kDebugMode`; that is the one place the rule allows console output. |
| `lib/core/utils/app_logger.dart:58-66` | `STYLE-LOG` | `warning` is allowed to reach the reporter. |
| `lib/core/utils/context_extension.dart:42-45` | `PROJ-OVR-3` | Text scale pinned at 1.0 is the recorded override. |
| `lib/core/utils/context_extension.dart:39` | `PROJ-OVR-7` | `shouldReduceMotion` is the overridden name and reads `MediaQuery.maybeDisableAnimationsOf`. |
| `lib/core/utils/context_extension.dart:14-23` | `UI-EDGE` | The only `SystemUiOverlayStyle` in `lib/`, applied once at the app root; `SystemUiMode.edgeToEdge` is set in `AppInitializer:30`. |
| `lib/sana_app.dart:60-62` | `AGENTS-6` | Tap-to-unfocus is centralised at the root with `context.unfocus()`, not per screen. |
| `lib/sana_app.dart:40-46` | `UI-L10N` | Forcing the `ar` locale is consistent with the Arabic-only override and a single supported locale; the delegates cover framework strings only. |
| `lib/sana_app.dart:22` | `ARCH-DI-4` | `sl<ThemeCubit>()` in `BlocProvider.value` is one of the three allowed resolution sites. |
| `lib/core/utils/app_bloc_observer.dart:10-37` | `STYLE-SIZE` | `BlocBase<dynamic>`/`Change<dynamic>` are the framework's own signatures, not a choice. |
| `lib/core/di/app_initializer.dart:22` | `STYLE-LOG` | `Get.isLogEnable = false` is set at startup as the rule asks. |
| `lib/main.dart:40` | `ARCH-ENV` | The `kDebugMode` fork wraps the debug preview widget, not business logic. |

## Notes for the next auditor

- `lib/sana_app.dart` exists where `architecture.md:6` says `lib/app.dart`. Ground rule 3 makes this a doc violation; it belongs in `docs/docs_root.md` or `config/config.md`.
- `project.md:44` omits `device_preview` and `flutter_localizations`; `main.dart:1` and `sana_app.dart:3` import them. Same doc row as above.
- `UTL-001` shows up in the services and repositories as `Failure(message: AppStrings.…)`. The services auditor should list those call sites; the type is fixed here, the sites are theirs.
- `lib/core/utils/app_validators.dart` validates Arabic input, which makes it a copy-adjacent file; the copy auditor should check the validator messages it returns from `AppStrings`.

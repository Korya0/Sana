# Violations — notifications

Scope: `lib/core/services/notifications/**` (11 files, 789 lines) and `test/core/services/notifications/**` (7 files, 1127 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 11 |
| nit | 5 |
| doc | 7 |
| **total** | **23** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| NTF-001 | `lib/core/services/notifications/local_notification_platform.dart:31-33`, `:83` | `DATA-TIME` | minor | `tz.local` is set once inside `initialize()`; a reminder scheduled after the device timezone changes (travel, DST) is converted with the stale zone, so it fires at the wrong wall time until the next app start | Re-read the device zone before each schedule, or store the instant in UTC and rebuild the wall time at schedule time |
| NTF-002 | `lib/core/services/notifications/notification_service.dart:216-226`, `:245-255` | `DATA-STORAGE` | minor | `rescheduleAll` calls `_register` per reminder, and `_register` reloads and re-encodes the whole store plus asks the platform for the exact-alarm state each time, so restoring 25 reminders does 25 full JSON encodes and 25 platform round-trips on the startup path | Load once, resolve `exact` once, schedule all, save once |
| NTF-003 | `lib/core/services/notifications/key_value_notification_store.dart:73` | `PROJ-ID` | doc | The map entry uses a Dart 3.9 null-aware element (`?item.payload`), the only occurrence in `lib/`, while `pubspec.yaml:8` and `project.md:8` pin Dart `^3.8.1`; the stated minimum SDK cannot compile this file | Raise the pinned SDK (pubspec and `project.md`) or drop the syntax |
| NTF-004 | `lib/core/services/notifications/notification_navigation.dart:11-21` | `ARCH-DI-1` | minor | The tap registry and `pendingPayload` are public mutable statics outside the container, and `clearHandlers()` exists only for tests; the dispatch surface has no lifetime owner | Make it a service registered in `app_injector`, inject it into the platform adapter, and drop the test-only API |
| NTF-005 | `lib/core/services/notifications/notification_service.dart:17-23` | `ARCH-DI-4` | nit | `batteryOptimization` defaults to the concrete `PermissionHandlerBatteryOptimizationPlatform` although the injector already passes it, so a missing registration is invisible | Make the parameter required and keep the wiring in `app_injector` |
| NTF-006 | `lib/core/services/notifications/notification_service.dart:31-283` | `STYLE-ORG` | minor | Ten methods repeat the same `try / log / return default` block (about 180 of 301 lines); the file is a list of near-identical guards around one call each | Extract one private guard helper at the boundary and let each method state only its call and its fallback |
| NTF-007 | `lib/core/services/notifications/notification_service.dart:1` | `STYLE-SIZE` | nit | File is 301 lines against the ~300 soft limit | Split the permission surface from the scheduling surface |
| NTF-008 | `lib/core/services/notifications/notification_service.dart:286-300` | `UI-FORMS` | minor | `schedule` accepts any `hour`, `minute` and weekday set, and `_nextOccurrence` falls back to tomorrow at `hour:minute` when nothing matches, so an empty weekday set silently arms a notification on a day the user never picked | Validate the reminder before scheduling and return a `Failure` for an empty or out-of-range weekday set instead of the tomorrow fallback |
| NTF-009 | `lib/core/services/notifications/app_notification.dart:1-33` | `STYLE-COMMENT` | nit | A public data class and a public hash function share one file with no `///` on either, while the sibling `NotificationBudget` documents its public members | Give `AppNotification` a one-line `///` and move the hash beside the constants it serves |
| NTF-010 | `lib/core/services/notifications/notification_constants.dart:5-6` | `STYLE-KEYS` | minor | The two persisted notification keys live in `NotificationConstants` while every other persisted key is in `AppStorageKeys`; the key test therefore cannot pin them, and the store test asserts the raw literals | Move both keys to `AppStorageKeys` and pin them in `test/core/services/local_storage/app_storage_keys_test.dart` |
| NTF-011 | `lib/core/services/notifications/notification_constants.dart:4` | `STYLE-NAME` | nit | The shared channel id is `azkar_reminders`, named after its first consumer, while the channel serves every feature (the visible name is neutral: `AppStrings.notificationChannelName`) | Introduce a neutral versioned channel id for new consumers and record the migration, since renaming a channel creates a second one on Android |
| NTF-012 | `lib/core/services/notifications/local_notification_platform.dart:1`, `:7-8`, `:124-127` | `UI-2` | minor | The adapter imports `colors_light.dart`/`colors_dark.dart` and branches on device brightness to pick the accent, duplicating the light/dark resolution that `AppColors` owns; a palette read from a service is the same branch the rule forbids in widgets | Expose one resolved-accent pair (or a small helper beside the palette) and read that, keeping the D-009 colour choice |
| NTF-013 | `lib/core/services/notifications/notification_service.dart:35`, `:48`, `:62`, `:78`, `:92` +5 | `STYLE-LOG` | minor | Every handled failure (a denied permission, a bad stored blob, an unavailable plugin) goes through `AppLogger.error`, which hard-codes `report: true`; once a sink is wired, ordinary denials arrive as crash reports and the "logged once and degraded" contract becomes noise | Add a `report:` flag to the logger call sites for expected failures, or split `error` from `failure` in `AppLogger` |
| NTF-020 | `docs/modules/services/notifications/README.md:42`, `:72` | `DOC-README` | doc | The README tells consumers to "pass your feature's `ownerLimit`" and describes `canAdd` as honouring "the passed per-owner limit"; no `ownerLimit` parameter exists anywhere in `lib/` | Delete the per-owner limit from the README, or implement it in `NotificationBudget.canAdd` |
| NTF-021 | `docs/modules/services/notifications/README.md:74`, `:75` | `DOC-README` | doc | Two sections describe `cancelByOwner` ("continues after a failure and saves the remaining list"); the service has only `cancel(String id)` | Replace both references with `cancel` and describe what it actually does |
| NTF-022 | `docs/modules/services/notifications/README.md:75` | `DOC-README` | doc | The README states `hasNotificationPermission`, `canScheduleExact` and `requestExactAlarms` "still pass platform errors to the caller"; all three catch and return `false`/`void` (lines 44-98) | Rewrite the line to say they log and degrade like the rest |
| NTF-023 | `docs/modules/services/notifications/README.md:77` | `DOC-README` | doc | The README says `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` "is not declared yet"; it is declared at `android/app/src/main/AndroidManifest.xml:18` | Delete the limitation and the pending-manifest note |
| NTF-024 | `docs/modules/services/notifications/README.md:78` | `DOC-README` | doc | The README says `AppStateView.exactAlarm` and `AppStateView.batteryOptimization` "exist but no consumer opens them yet"; both are rendered by `azkar_reminder_form_bottom_sheet.dart:218,227` and `salawat_repeat_permission_bottom_sheet.dart:128,136` | Delete the stale sentence |
| NTF-025 | `docs/modules/services/notifications/spec.md:55` | `DOC-SPEC-5` | doc | Part 4 marks `[x]` "A full integration test suite covers permission, scheduling, cancellation and rescheduling flows"; the repository has no `integration_test/` (the README itself says so at line 142) | Uncheck it and point at the backlog entry, as ground rule 6 asks |
| NTF-030 | `test/core/services/notifications/*.dart` (5 files), `notification_service_test.dart:1` | `TEST-4` | minor | No file opens a group named for its subject class: `app_notification_test`, `notification_budget_test`, `notification_navigation_test`, `key_value_notification_store_test` and `permission_handler_battery_optimization_platform_test` have flat `test()` lists, and the other two group by method rather than by class | Wrap each file's tests in one `group('<Class>')` |
| NTF-031 | `test/core/services/notifications/key_value_notification_store_test.dart:61`, `:75`, `:82`, `:133` | `STYLE-KEYS` | nit | The tests assert the storage keys as raw literals (`'active_notifications'`, `'active_notifications_unreadable'`) instead of the constants that write them | Reference `NotificationConstants.storageKey` and `unreadableStorageKey` |
| NTF-032 | `test/core/services/notifications/local_notification_platform_test.dart:56-169` | `TEST-WHAT` | minor | `initialize()` is never exercised: the timezone setup, plugin initialization and the terminated-app launch-details branch (lines 42-49 of the adapter) have no test, so the cold-start payload path is unverified | Add fake-plugin tests for `initialize` with and without launch details |
| NTF-033 | `pubspec.yaml:66-68` | `DATA-PKG-5` | minor | `flutter_local_notifications`, `timezone`, `flutter_timezone` and `permission_handler` are used here and none is recorded in `docs/decisions.md` (which holds only D-001 and D-002) | Record each package, version, reason and the rejected alternative |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `local_notification_platform.dart:105-113` | — | A 2-6 weekday selection stays one-shot. It is stated in the code comment, in README:53 and in the azkar spec as an unchecked requirement (spec.md:208), so the doc does not claim otherwise |
| `local_notification_platform.dart:43-49` | — | The cold-start launch-details path is real and documented (README:61); the tap is replayed with `navigate: false` |
| `app_notification.dart:1-8` | `STYLE-NAME` | The FNV hash is a stable 31-bit platform id with a test pinning the value across releases; the collision note is in README:55 |
| `notification_budget.dart:4-10` | `UI-1` | 30 and 5 are documented budget tokens with the reason in D-006, not magic numbers |
| `notification_service.dart:198-199` | — | Reconciling the store after a failed platform cancel is deliberate and tested |
| `local_notification_platform.dart:97-99` | — | The exact/inexact fallback follows `canScheduleExactNotifications()` and is tested both ways |
| `notification_navigation.dart:66-73` | — | Dispatching after the first frame is the documented warm-start contract (README:61) and is covered by a router test |
| `spec.md:3` vs `README.md:4` | `DOC-LIFE` | A spec kept at `Production` with the README at `In development` is exactly the lifecycle the standard describes |
| `spec.md:9`, `README.md:9` | `DOC-SPEC-4` | A `Pending` Goal is what the standard asks an agent to leave |
| `spec.md:20`, `:22` | `DOC-SPEC-5` | The exact-alarm and inexact-fallback explanations now exist in the two permission sheets |
| `notification_constants.dart:1-2` | — | `abstract final class` with a private constructor; the constructor is unreachable but harmless here (see VOL-006 for the same pattern flagged where it is duplicated) |
| `README.md:45` | — | The boot receiver is declared at `AndroidManifest.xml:75` |

## Notes for the next auditor

- `AppLogger` (`lib/core/utils/app_logger.dart:68-76`) has no `report:` parameter and always reports `error`/`warning`; every service in `core/services` inherits the problem in NTF-013. Root cause belongs to `core/utils` (`core-foundation`).
- `test/core/services/notifications/` is the only services test folder that exercises a view: the four notification state views are tested in `test/core/widgets/states/app_state_view_notification_test.dart` (`core-widgets`).
- `AzkarNotificationNavigation.register()` / `SalawatRepeatNotificationNavigation.register()` are called from `core/di/features/*_di.dart`, which is the only place the static registry is populated (`core-router-di`).
- The azkar reminder path calls `NotificationService.schedule` from `azkar_reminders_cubit.dart:194,227`; whether the cubit double-schedules on retry belongs to `azkar-cubits-views`.

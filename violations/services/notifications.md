# Violations — notifications

Scope: `lib/core/services/notifications/**` (11 files, 789 lines) and `test/core/services/notifications/**` (7 files, 1127 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 12 |
| nit | 6 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| NTF-001 | `lib/core/services/notifications/local_notification_platform.dart:31-33`, `:83` | `DATA-TIME` | minor | `tz.local` is set once inside `initialize()`; a reminder scheduled after the device timezone changes (travel, DST) is converted with the stale zone, so it fires at the wrong wall time until the next app start | Re-read the device zone before each schedule, or store the instant in UTC and rebuild the wall time at schedule time |
| NTF-002 | `lib/core/services/notifications/notification_service.dart:216-226`, `:245-255` | `DATA-STORAGE` | minor | `rescheduleAll` calls `_register` per reminder, and `_register` reloads and re-encodes the whole store plus asks the platform for the exact-alarm state each time, so restoring 25 reminders does 25 full JSON encodes and 25 platform round-trips on the startup path | Load once, resolve `exact` once, schedule all, save once |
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
| NTF-031 | `test/core/services/notifications/key_value_notification_store_test.dart:61`, `:75`, `:82`, `:133` | `STYLE-KEYS` | nit | The tests assert the storage keys as raw literals (`'active_notifications'`, `'active_notifications_unreadable'`) instead of the constants that write them | Reference `NotificationConstants.storageKey` and `unreadableStorageKey` |
| NTF-032 | `test/core/services/notifications/local_notification_platform_test.dart:56-169` | `TEST-WHAT` | minor | `initialize()` is never exercised: the timezone setup, plugin initialization and the terminated-app launch-details branch (lines 42-49 of the adapter) have no test, so the cold-start payload path is unverified | Add fake-plugin tests for `initialize` with and without launch details |
| NTF-034 | `lib/core/services/notifications/key_value_notification_store.dart:60-61`, `:81-96` | `DATA-STORAGE` | minor | `save` writes `storageVersionKey: storageVersion`, and `_decode` never reads it: a stored blob is decoded as v1 whatever its `version` says, so a later v2 envelope is accepted as v1 instead of being migrated or backed up. `DATA-STORAGE` asks for a versioned schema with migrations, and the app's own `VersionedListStore` does check (`versioned_list_store.dart:131-147`, "newer schema, reading best effort"), which makes this store the outlier | Read `decoded[storageVersionKey]` in `_decode` and send an unknown version down the existing unreadable-backup path |
| NTF-035 | `lib/core/services/notifications/notification_service.dart:166-173` | `STYLE-ASYNC` | minor | The budget check reads the store and passes the result to `NotificationBudget.canAdd`, then `await _register` re-reads and writes the store. Two schedules started before the first await of `_register` completes both see the same list and both pass, so the 25-slot schedulable cap (and the adhan reserve it protects) can be exceeded. `_register` re-reads the store after its awaits, so the lost item is not lost, only the cap | Re-check the cap inside `_register` after the await, or hold an in-flight flag while a schedule is running, as the async section asks for an action that can fire twice |
| NTF-036 | `lib/core/services/notifications/local_notification_platform.dart:31` | `PERF-12` | nit | `tzdata.initializeTimeZones()` parses the whole IANA database synchronously inside the startup chain: `app_initializer.dart:40` awaits `initialize()` before the first frame, and nothing needs a zone until the first `zonedSchedule` at `:83`. The plugin init and the launch-details read do belong on that path; the zone data does not | Load the zone database on first use, or after the first frame, and keep the startup path to the plugin init |
| NTF-037 | `lib/core/services/notifications/key_value_notification_store.dart:95`, `:99-113` | `DATA-STORAGE` | minor | `_decode` maps every stored item through `_toNotification`, whose casts are unguarded (`json[keyId] as String`, `hour as int`, `weekdays as List`). One bad field throws out of the whole `map`, `load()` catches it, backs the blob up and returns `const []`, so a single corrupt reminder discards every reminder the user has. The app's other persisted list does the opposite: `lib/features/azkar/data/data_sources/versioned_list_store.dart:151-169` skips a corrupt item, logs it and keeps the rest (`skipped a corrupt ...`, `hadCorruption`); `NTF-034` already records that this store is the outlier on the envelope it shares with that one. The whole-list drop is the shipped behaviour, not an accident: `test/core/services/notifications/key_value_notification_store_test.dart:158-176` asserts `store.load()` is empty after one item carries `hour: 'eight'` | Decode per item and skip a bad one (log once, keep the rest), keeping the unreadable backup for the case where the envelope itself cannot be read |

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
| `notification_constants.dart:1-2` | — | `abstract final class` with a private constructor; the constructor is unreachable but harmless here (the same pattern in `volume_buttons_constants.dart` was filed as `VOL-006` and withdrawn in pass 3) |
| `README.md:45` | — | The boot receiver is declared at `AndroidManifest.xml:75` |

## Notes for the next auditor

- Doc defects for this area are owned by `docs/docs_services.md`; 7 doc row(s) moved there (3 filed as new, the rest already existed).
- `AppLogger` (`lib/core/utils/app_logger.dart:68-76`) has no `report:` parameter and always reports `error`/`warning`; every service in `core/services` inherits the problem in NTF-013. Root cause belongs to `core/utils` (`core-foundation`).
- `test/core/services/notifications/` is the only services test folder that exercises a view: the four notification state views are tested in `test/core/widgets/states/app_state_view_notification_test.dart` (`core-widgets`).
- `AzkarNotificationNavigation.register()` / `SalawatRepeatNotificationNavigation.register()` are called from `core/di/features/*_di.dart`, which is the only place the static registry is populated (`core-router-di`).
- The azkar reminder path calls `NotificationService.schedule` from `azkar_reminders_cubit.dart:194,227`; whether the cubit double-schedules on retry belongs to `azkar-cubits-views`.

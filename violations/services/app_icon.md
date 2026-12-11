# Violations — app_icon

Scope: `lib/core/services/app_icon/**` (2 files, 116 lines) and `test/core/services/app_icon/**` (3 files, 255 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 4 |
| nit | 5 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| AIC-001 | `lib/core/services/app_icon/app_icon_service.dart:6-10` | `STYLE-NAME` | nit | The contract is a plain `abstract class` although it carries no implementation or state; every sibling contract in `core/services` (location, notifications, storage, microphone, battery) is `abstract interface class` | Declare it `abstract interface class` |
| AIC-002 | `lib/core/services/app_icon/app_icon_service_impl.dart:9-88` | `ARCH-FOLD` | minor | One file holds four public types: `AppIconConstants`, `AppIconPlatform`, `MethodChannelAppIconPlatform` and `AppIconServiceImpl`, while the structure asks for one public class per file and a service folder of contract + adapter + impl + constants | Split into `app_icon_constants.dart`, `app_icon_platform.dart` and `method_channel_app_icon_platform.dart` |
| AIC-003 | `lib/core/services/app_icon/app_icon_service_impl.dart:9` | `STYLE-NAME` | nit | The service's constants are called `AppIconConstants`; the table asks for `<Service>Constants` (`AppIconServiceConstants`), and the `App` prefix is the app-wide constants tier | Rename, and keep it beside the service |
| AIC-004 | `lib/core/services/app_icon/app_icon_service.dart:12-13`, `app_icon_service_impl.dart:9-10` | `STYLE-NAME` | nit | Both holders are `abstract final class` *and* carry a private constructor whose body is unreachable: `abstract final` already prevents instantiation and extension | Delete the two constructors |
| AIC-005 | `lib/core/services/app_icon/app_icon_service.dart:1`, `:12-26` | `ARCH-DIR` | minor | The contract file imports `package:flutter/material.dart` to host `AppIconVariantResolver`, a `ThemeMode`/`Brightness` mapping that belongs to the UI layer and is only used by `AppIconBinding`; a service contract now depends on a presentation type | Move the resolver to `core/utils` (or `core/widgets`) and keep the service contract free of `material` |
| AIC-006 | `lib/core/services/app_icon/app_icon_service_impl.dart:60` | `ARCH-ERR` | minor | `apply` returns `Success` both when the platform is unsupported and when a switch is already running, so a variant requested during a switch is dropped silently and the caller cannot tell the three outcomes apart; `AppIconBinding` fires on `paused`, `hidden` and `detached` in one leave, so the drop is reachable | Return a distinct result for "already switching" (or keep the last requested variant and apply it once the current switch finishes) |
| AIC-007 | `test/core/services/app_icon/app_icon_service_impl_test.dart:11`, `app_icon_variant_resolver_test.dart:5`, `method_channel_app_icon_platform_test.dart:7` | `TEST-4` | minor | No group per class in any of the folder's three files: ten flat `test()` calls in the first two (7 in `app_icon_service_impl_test.dart`, 3 in `app_icon_variant_resolver_test.dart`), plus 4 more in `method_channel_app_icon_platform_test.dart`, none inside a `group(...)` | Wrap each file's tests in one group |
| AIC-008 | `test/core/services/app_icon/app_icon_service_impl_test.dart:124-137`, `app_icon_variant_resolver_test.dart:1-56` | `TEST-2` | nit | `_RecordingLogger` is not a local helper: it is re-declared in ten test files across nine folders (`theme_cubit_test.dart:99`, `location_service_impl_test.dart:75`, `notification_service_test.dart:114`, `key_value_notification_store_test.dart:22`, `volume_buttons_service_test.dart:143`, `qibla_repository_impl_test.dart:398`, `compass_local_data_source_impl_test.dart:166`, `qibla_cubit_test.dart:583`, `initialize_quran_use_case_test.dart:65`, `app_icon_service_impl_test.dart:124`), while `test/helpers/` holds two unrelated files (`fake_volume_buttons_service.dart`, `scroll_assertions.dart`). "Move it once a second folder needs it" is overdue by eight folders | Move one `_RecordingLogger` to `test/helpers/` and delete the ten copies |
| AIC-009 | `lib/core/services/app_icon/app_icon_service_impl.dart:16`, `lib/core/services/volume_buttons/volume_buttons_service.dart:5` | `STYLE-NAME` | nit | Two pure contracts are plain `abstract class`, although every other contract in `core/services` is `abstract interface class` (`AppKeyValueStore:1`, `LocationService:4`, `LocationPlatform:3`, `MicrophonePermissionService:5`, `NotificationPlatform:3`, `NotificationStore:3`, `BatteryOptimizationPlatform:1`). `AIC-001` flags only `AppIconService`, so the two contracts that have an implementation beside them are left behind | Declare `AppIconPlatform` and `VolumeButtonsService` `abstract interface class` |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `app_icon_service_impl.dart:30-31` | `DATA-PLATFORM` | `MethodChannelAppIconPlatform` wraps the channel properly, takes an optional `MethodChannel`, and the channel name/method follow `sana/<feature_snake>` + `lowerCamelCase` |
| `app_icon_service_impl.dart:67-74` | `ARCH-ERR` | Treating `MissingPluginException` as "no work to do" is documented in the logo README's edge cases and is covered by a test |
| `app_icon_service_impl.dart:66-84` | — | `PlatformException` → `GeneralFailure` and anything else → `UnknownFailure`, both logged once at the boundary with error and stack trace |
| `app_icon_service_impl.dart:52`, `:62`, `:85-87` | `STYLE-ASYNC` | The in-flight flag is reset in `finally`, so a throw cannot leave the service permanently skipping |
| `app_icon_service.dart:15` | `STYLE-COMMENT` | The one comment explains a non-obvious choice (the system mode is resolved when the app leaves the screen), not the code |
| `app_icon_service_impl.dart:38` | `STYLE-NAME` | `variant.name` as the channel payload gives the lowercase `'light'`/`'dark'` the MethodChannel rule asks for, and `AppIconChannel.kt:14-15` matches it |
| `test/core/services/app_icon/method_channel_app_icon_platform_test.dart:28-34` | `TEST-3` | `debugDefaultTargetPlatformOverride` is set and cleared in `tearDown`; no real platform is touched |

## Notes for the next auditor

- `AIC-009` also cites `lib/core/services/volume_buttons/volume_buttons_service.dart:5`; it is filed here once and noted in `volume_buttons.md`.

- Doc defects for this area are owned by `docs/docs_services.md`; 3 doc row(s) moved there (3 filed as new, the rest already existed).
- `lib/core/widgets/app_icon_binding.dart:38` resolves `sl<AppIconService>()` inside a widget's `didChangeDependencies`, which `AGENTS-3` forbids; the file belongs to `core-widgets`.
- The same Android-support check is duplicated here, in `volume_buttons_service.dart:20-21` and in `permission_handler_battery_optimization_platform.dart:11-12` (VOL-001).
- `LocalNotificationPlatform` picks the notification accent from the same two palettes this service's icons follow; the palette read is flagged in `notifications.md` NTF-012.

# Violations — app_icon

Scope: `lib/core/services/app_icon/**` (2 files, 116 lines) and `test/core/services/app_icon/**` (3 files, 255 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 4 |
| nit | 4 |
| doc | 3 |
| **total** | **11** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| AIC-001 | `lib/core/services/app_icon/app_icon_service.dart:6-10` | `STYLE-NAME` | nit | The contract is a plain `abstract class` although it carries no implementation or state; every sibling contract in `core/services` (location, notifications, storage, microphone, battery) is `abstract interface class` | Declare it `abstract interface class` |
| AIC-002 | `lib/core/services/app_icon/app_icon_service_impl.dart:9-88` | `ARCH-FOLD` | minor | One file holds four public types: `AppIconConstants`, `AppIconPlatform`, `MethodChannelAppIconPlatform` and `AppIconServiceImpl`, while the structure asks for one public class per file and a service folder of contract + adapter + impl + constants | Split into `app_icon_constants.dart`, `app_icon_platform.dart` and `method_channel_app_icon_platform.dart` |
| AIC-003 | `lib/core/services/app_icon/app_icon_service_impl.dart:9` | `STYLE-NAME` | nit | The service's constants are called `AppIconConstants`; the table asks for `<Service>Constants` (`AppIconServiceConstants`), and the `App` prefix is the app-wide constants tier | Rename, and keep it beside the service |
| AIC-004 | `lib/core/services/app_icon/app_icon_service.dart:12-13`, `app_icon_service_impl.dart:9-10` | `STYLE-NAME` | nit | Both holders are `abstract final class` *and* carry a private constructor whose body is unreachable: `abstract final` already prevents instantiation and extension | Delete the two constructors |
| AIC-005 | `lib/core/services/app_icon/app_icon_service.dart:1`, `:12-26` | `ARCH-DIR` | minor | The contract file imports `package:flutter/material.dart` to host `AppIconVariantResolver`, a `ThemeMode`/`Brightness` mapping that belongs to the UI layer and is only used by `AppIconBinding`; a service contract now depends on a presentation type | Move the resolver to `core/utils` (or `core/widgets`) and keep the service contract free of `material` |
| AIC-006 | `lib/core/services/app_icon/app_icon_service_impl.dart:60` | `ARCH-ERR` | minor | `apply` returns `Success` both when the platform is unsupported and when a switch is already running, so a variant requested during a switch is dropped silently and the caller cannot tell the three outcomes apart; `AppIconBinding` fires on `paused`, `hidden` and `detached` in one leave, so the drop is reachable | Return a distinct result for "already switching" (or keep the last requested variant and apply it once the current switch finishes) |
| AIC-007 | `test/core/services/app_icon/app_icon_service_impl_test.dart:11`, `app_icon_variant_resolver_test.dart:5` | `TEST-4` | minor | No group per class in either file: eleven flat `test()` calls, none inside `group('AppIconServiceImpl')` or `group('AppIconVariantResolver')` | Wrap each file's tests in one group |
| AIC-008 | `test/core/services/app_icon/app_icon_service_impl_test.dart:124-137`, `app_icon_variant_resolver_test.dart:1-56` | `TEST-2` | nit | Three test files declare three unrelated local helpers (`_FakePlatform`, `_RecordingLogger`) and none of them is shared, while `test/helpers/` already holds the shared doubles | Move `_RecordingLogger` to `test/helpers/` once a second folder needs it |
| AIC-020 | `docs/modules/services/logo/README.md:13-19` | `DOC-README` | doc | Sources of Truth lists seven files; the standard caps it at 3 to 6 | Fold the asset and manifest lines into one, or drop the SVG/pubspec line |
| AIC-021 | `docs/modules/services/logo/README.md:1-221` | `DOC-README` | doc | The README is 221 lines against the 80-200 typical size, with an 11-decision log and a 20-row behavior matrix inline | Move the decisions to `services/logo/decisions.md` (the standard allows the split past ~300 lines of README) or trim the matrix |
| AIC-022 | `docs/modules/services/logo/` | `DOC-LAYOUT` | doc | The service folder in `lib/` is `app_icon` and the code names every type `AppIcon*`, while the doc folder and the index call it `logo`; one name per concept is the rule, and the index row reads "Logo (app icon)" to bridge the gap | Rename the doc folder to `services/app_icon/` and update `docs/modules/README.md` and the links |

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

- `lib/core/widgets/app_icon_binding.dart:38` resolves `sl<AppIconService>()` inside a widget's `didChangeDependencies`, which `AGENTS-3` forbids; the file belongs to `core-widgets`.
- The same Android-support check is duplicated here, in `volume_buttons_service.dart:20-21` and in `permission_handler_battery_optimization_platform.dart:11-12` (VOL-001).
- `LocalNotificationPlatform` picks the notification accent from the same two palettes this service's icons follow; the palette read is flagged in `notifications.md` NTF-012.

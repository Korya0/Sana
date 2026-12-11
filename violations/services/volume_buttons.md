# Violations — volume_buttons

Scope: `lib/core/services/volume_buttons/**` (3 files, 105 lines) and `test/core/services/volume_buttons/**` (1 file, 150 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 6 |
| nit | 4 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| VOL-001 | `lib/core/services/volume_buttons/volume_buttons_service.dart:16-22`, `lib/core/services/app_icon/app_icon_service_impl.dart:29-31`, `lib/core/services/notifications/permission_handler_battery_optimization_platform.dart:11-12` | `STYLE-ORG` | minor | The Android-support test `!kIsWeb && defaultTargetPlatform == TargetPlatform.android` is written three times in three services, and the volume one is dressed up as a `VolumeButtonsPlatform` holder that wraps nothing | Put one support constant in `core/constants` and read it from all three |
| VOL-002 | `lib/core/services/volume_buttons/volume_buttons_service.dart:16-22` | `STYLE-NAME` | minor | `VolumeButtonsPlatform` carries the `*Platform` suffix, which the table reserves for a class wrapping one plugin or OS API; this one is a static-only boolean and shadows the real adapter that lives in the impl file | Replace it with the shared support constant from VOL-001 |
| VOL-003 | `lib/core/services/volume_buttons/volume_buttons_service_impl.dart:8-10` | `PERF-9` | minor | The constructor registers `_channel.setMethodCallHandler` and the service has no `close()`/`dispose()`, so the handler and its captured logger live for the app's lifetime and cannot be cleared, unlike the native side which clears its handlers in `MainActivity.onDestroy` | Add `close()` that clears the handler and detaches, and call it from the container teardown |
| VOL-004 | `lib/core/services/volume_buttons/volume_buttons_service_impl.dart:27`, `:37` | `STYLE-ASYNC` | minor | `_setEnabled(true)` and `_setEnabled(false)` are `Future`s fired from `void` methods with no `await` and no `unawaited(...)`, so a rejected native call is dropped without a trace at the call site | `unawaited(_setEnabled(true))` with the reason, or make `attach`/`detach` return the future |
| VOL-005 | `lib/core/services/volume_buttons/volume_buttons_service_impl.dart:13-15` | `ARCH-DI-4` | minor | The `MethodChannel` is built in a field initializer with no seam, so the only way to test the service is to mock the platform channel globally; `MethodChannelAppIconPlatform` next door takes an optional channel for exactly this reason | Accept an optional `MethodChannel` in the constructor |
| VOL-006 | `lib/core/services/volume_buttons/volume_buttons_constants.dart:1-2` | `STYLE-NAME` | nit | `abstract final class` with a private constructor whose body is unreachable: `abstract final` already prevents instantiation and extension | Delete the constructor |
| VOL-007 | `test/core/services/volume_buttons/volume_buttons_service_test.dart:11` | `STYLE-KEYS` | nit | The channel name is a raw literal (`MethodChannel('sana/volume_buttons')`) instead of `VolumeButtonsConstants.channelName`, so a rename would silently leave the test mocking a channel nobody uses | Reference the constant |
| VOL-008 | `test/core/services/volume_buttons/volume_buttons_service_test.dart:8-124` | `TEST-4` | minor | No group per class: seven flat `test()` calls, none inside a `group('VolumeButtonsServiceImpl')` | Wrap them in one group |
| VOL-009 | `test/core/services/volume_buttons/volume_buttons_service_test.dart:119-120` | `TEST-3` | nit | The test observes the unawaited native call with `await Future<void>.delayed(Duration.zero)`, an arbitrary delay; once VOL-004 returns the future it can await it instead | Await the returned future |
| VOL-010 | `lib/core/services/volume_buttons/volume_buttons_service_impl.dart:49`, `:55` | `STYLE-LOG` | nit | Both log tags are `VolumeButtons:`, while the rule fixes the message as `'<ClassNameWithoutImpl>: <operation> failed'` and the sibling services use their full name (`AppIconService:`, `LocationService:`, `NotificationService:`, `KeyValueNotificationStore:`). A log search for the service name misses these two lines | Tag them `VolumeButtonsService:` |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `volume_buttons_service.dart:5-14` | `STYLE-NAME` | `attach`/`detach` with an identity check is documented ("only when the caller still owns the handler") and tested three ways |
| `volume_buttons_service_impl.dart:63-73` | `STYLE-MODERN` | The `switch` over `call.arguments` with a `_` default is the exhaustive pattern form the standard asks for |
| `volume_buttons_service_impl.dart:47-59` | — | `MissingPluginException` as a warning and `PlatformException` as an error matches the documented degrade path and is tested |
| `volume_buttons_service_impl.dart:31-38` | — | `detach` by a previous owner leaving the channel enabled is a documented guard and has a test |
| `MainActivity.kt:68-72` | — | The native `onPause` reset is a safety net; `VolumeCounterBinding` re-attaches on resume, so the Dart state is not stale |
| `volume_buttons_constants.dart:4-8` | `STYLE-KEYS` | Channel id, method names and payload strings all live in the service constants file and the payload strings are lowercase, as the standard asks |
| `test/core/services/volume_buttons/volume_buttons_service_test.dart:29-43` | — | The support test covers both the holder and the service, and restores `debugDefaultTargetPlatformOverride` in `tearDown` |

## Notes for the next auditor

- `VolumeButtonsService` is a plain `abstract class` where `code-style.md:61` asks a pure contract to be `abstract interface class`; the row is filed once as `AIC-009` in `app_icon.md`.

- `test/helpers/fake_volume_buttons_service.dart` exists and is used by the azkar view tests, while `test/features/azkar/presentation/widgets/volume_counter_binding_test.dart:272` defines its own `_FakeVolumeButtonsService`: the shared fake and the local one duplicate each other (`azkar-widgets-b`).
- `lib/features/azkar/presentation/widgets/common/volume_button_count_toggle_tile.dart:41` reads `VolumeButtonsPlatform.isSupported` directly instead of through the service, so the support check is also reachable from a widget (`azkar-widgets-a`).
- The app-icon service repeats the same Android check (VOL-001); the duplication is also recorded in `app_icon.md` Notes.

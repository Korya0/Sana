# Violations — location

Scope: `lib/core/services/location/**` (5 files, 276 lines) and `test/core/services/location/**` (1 file, 339 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 1 |
| minor | 7 |
| nit | 3 |
| doc | 3 |
| **total** | **14** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| LOC-001 | `lib/core/services/location/location_service.dart:6-9` | `DATA-PERM`, `CR-SENS` | major | `checkPermission`/`requestPermission` return `Result<bool>`, and the adapter asks `permission_handler` for a granted/not-granted boolean (lines 15-20 of the adapter). Permanently denied cannot be expressed at all, so no consumer can offer the settings route only for the case that needs it, while the microphone service next door models granted/denied/permanentlyDenied | Return a three-value status like `MicrophonePermissionStatus` and read it from an API that reports denied-forever (`Geolocator.checkPermission`) |
| LOC-002 | `lib/core/services/location/location_service_impl.dart:104-125`, `:129-150` | `ARCH-ERR` | minor | Both settings methods report the wrong cause on a throw: `openAppSettings` returns `GeneralFailure(locationPermissionDeniedTitle)` and `openLocationSettings` returns `GeneralFailure(locationUnavailableTitle)`, while `AppStrings.locationSettingsError` already exists and is used for the "not opened" branch two lines above | Use `locationSettingsError` in both catch blocks |
| LOC-003 | `lib/core/services/location/location_service_impl.dart:22-150` | `STYLE-ORG` | minor | Six methods repeat the same `try / on Failure / on Object catch / log / return` block; 129 of the file's 151 lines are that skeleton around six single calls | Extract one guard helper at the boundary and let each method pass its call, its failure type and its message |
| LOC-004 | `lib/core/services/location/location_service_impl.dart:60-75` | `DATA-PERM` | minor | `getCurrentLocation` does not check permission before asking for a fix; a permission denial raised by the plugin is caught by the catch-all and becomes `LocationFailure`, so a caller cannot tell "permission denied" from "no fix available" | Check permission first and return `PermissionFailure` for the denial case |
| LOC-005 | `lib/core/services/location/location_service_impl.dart:79-100` | `STYLE-SIZE` | nit | The stream is wrapped in a `StreamTransformer.fromHandlers` whose `handleData` is a no-op pass-through (`sink.add(fix)`), so the transformer only exists to map errors | Use `handleError` on the stream, or a typed `.map` plus `.handleError`, and drop the transformer |
| LOC-006 | `lib/core/services/location/location_service_impl.dart:17-18` | `STYLE-NAME` | nit | `logger` and `platform` are public mutable-looking fields (they are final but unprefixed) while every sibling service keeps `_logger`/`_platform` | Make both private |
| LOC-007 | `lib/core/services/location/location_fix.dart:16`, `lib/core/services/location/geolocator_location_platform.dart:63` | `DATA-TIME` | minor | `takenAt` is `Position.timestamp`, i.e. device local time, and is never normalised; a stored or compared fix carries no zone and a Qibla cache comparison across a timezone change is ambiguous | Store UTC (`position.timestamp.toUtc()`) and convert at render |
| LOC-008 | `lib/core/services/location/location_service_impl.dart:79-100` | `DATA-RT` | minor | `watchLocation` exposes the plugin stream directly: no reconnect, no backoff and no recovery, so one transient platform error ends the position stream for the rest of the session and the consumer must recreate the whole cubit | Reconnect with backoff, or emit a terminal state the cubit can restart deliberately |
| LOC-009 | `lib/core/services/location/geolocator_location_platform.dart:15` | `STYLE-TOOL` | nit | Line 15 is 88 characters and is the only over-length code line in the folder (the other long lines are import URIs), so the file is not `dart format`-clean | Re-run `dart format` on the folder |
| LOC-010 | `test/core/services/location/` (missing file) | `TEST-WHAT` | minor | Only `LocationServiceImpl` is tested; `GeolocatorLocationPlatform` (65 lines, the one place plugin types, `hasHeading` and the time limit are mapped) has no test at all, although the app-icon adapter does have one | Add a test that maps a `Position` to a `LocationFix`, including the null-heading case, and asserts the `LocationSettings` passed to the plugin |
| LOC-011 | `pubspec.yaml:53`, `:59` | `DATA-PKG-5` | minor | `geolocator` and `permission_handler` are used here and neither is recorded in `docs/decisions.md` | Record package, version, reason and the rejected alternative |
| LOC-020 | `docs/modules/services/location/spec.md:18` | `DOC-SPEC-5` | doc | `[x]` "The app checks permission status before every location request" is not backed: `getCurrentLocation` has no guard (LOC-004), and only the Qibla cubit checks before calling | Uncheck it, or implement the guard in the service and keep it checked |
| LOC-021 | `docs/modules/services/location/spec.md:46` | `DOC-SPEC-5` | doc | `[x]` "Verify that every location service file has complete unit and widget test coverage" is false: the geolocator adapter has no test (LOC-010) | Uncheck it and list the untested file |
| LOC-022 | `docs/modules/services/location/spec.md:47` | `DOC-SPEC-5` | doc | `[x]` "A full integration test suite covers permission, success, denial, service-off and no-fix flows" while the README states at line 86 that the `integration_test/` suite was removed from the repository | Uncheck it and point at the backlog entry (ground rule 6: record the missing suite once) |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `geolocator_location_platform.dart:15-20` | `DATA-PKG-1` | Mixing `permission_handler` for the permission and `geolocator` for fixes is a documented decision (README:39); only the *information loss* is flagged in LOC-001 |
| `geolocator_location_platform.dart:24-39` | — | Throwing `LocationFailure` before asking for a fix is exactly what README:44 describes, and the service passes it through unlogged |
| `location_service_impl.dart:35`, `:53` | `ARCH-ERR` | `PermissionFailure` for permission calls, `LocationFailure` for positions and `GeneralFailure` for settings match README:46 |
| `location_fix.dart:1-17` | `STYLE-NAME` | `LocationFix` is the value-object name `code-style.md:61` uses as its own example |
| `location_service.dart:15` | `DATA-RT` | `watchLocation` returns a typed `Stream<LocationFix>` and errors arrive as `Failure`s; the missing reconnect is flagged once, in LOC-008 |
| `location_service_impl.dart:25`, `:44`, `:63`, `:113`, `:138` | — | Passing an existing `Failure` through without logging is the one-owner-per-error rule and is tested |
| `spec.md:19` | `DOC-SPEC-5` | "Rechecks permission automatically when the user returns from system settings" holds: `qibla_cubit.dart:93-99` rechecks on resume |
| `spec.md:3` vs `README.md:4` | `DOC-LIFE` | A spec at `Production` with the README at `In development` is the documented lifecycle |
| `spec.md:9`, `README.md:9` | `DOC-SPEC-4` | A `Pending` Goal is what the standard asks an agent to leave |
| `README.md:45` | `DATA-TIME` | The 12-second limit uses the `AppDurations.s12` token and the timeout is logged and converted |
| `README.md:48` | — | `heading` is null unless `Position.hasHeading`; no `0.0` placeholder leaks |

## Notes for the next auditor

- `LocationLocalDataSourceImpl.getCurrentLocation` (`lib/features/qibla/data/data_sources/location_local_data_source_impl.dart:21`) throws a `Failure` out of a data source; that boundary belongs to `qibla-quran`.
- `QiblaRepositoryImpl` takes both the data source and `LocationService` (lines 22-29), so the service is injected twice on the same path (`qibla-quran`).
- No service README covers `local_storage`, `microphone`, `volume_buttons`, `clipboard` or `firebase`; the gap is tracked in `docs/backlog.md:14`, so it is not listed as a violation here.

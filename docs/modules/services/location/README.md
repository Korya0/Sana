# Location

> **Last reviewed:** 2026-12-07
> **Status:** In development (developer decision, 2026-12-07)
> **Approved:** Confirmed in production by the developer on 2026-11-28 after testing on `SM A226B`; reopened on 2026-12-07 for the follow-up decisions below.

## Purpose & Scope

- **Goal:** Let every feature get the user's current location, with a clear permission flow, from one shared service - so Qibla and future prayer-time features always work from the same fresh, typed location result.
- **Out of scope:** Saved or manual locations, continuous background tracking, geocoding and maps.

## Sources of Truth

- `lib/core/services/location/location_service.dart` (the contract consumers use)
- `lib/core/services/location/location_service_impl.dart` (`LocationServiceImpl`)
- `lib/core/services/location/geolocator_location_platform.dart` (plugin adapter)
- `lib/core/services/location/location_fix.dart` (one reading)
- `lib/features/qibla/data/data_sources/location_local_data_source_impl.dart` (current consumer)

## Guidelines for consuming features

- The Qibla feature and future prayer-time features must use this service instead of calling the location plugin directly.
- Keep the permission flow already used by Qibla: check → explain → request → denied with steps and a settings button.
- Every request must return a fresh GPS reading. Do not cache or persist a location for consumers.
- Return a typed result with latitude, longitude, heading and timestamp; never leak a raw exception.
- Recheck permission when the app resumes or the user returns from settings.

## Architecture & Flow

```mermaid
flowchart LR
  C[Qibla repository / future features] --> S[LocationService]
  S --> P[LocationPlatform]
  P --> G[geolocator<br/>fixes + position stream]
  P --> PH[permission_handler<br/>permission + app settings]
```

- One-shot calls return `Result<T>`; `watchLocation()` returns a `Stream<LocationFix>` whose errors are typed `Failure`s: the service logs a raw plugin error once and converts it, and an existing `Failure` passes through unlogged.
- Permission checks and requests go through `permission_handler`, while fixes come from `geolocator`; both address the same Android location permission.
- Every call asks the device again; nothing is cached or stored.

## Edge Cases & Limitations

- **Location services off:** the current-position call fails before asking for a fix (`LocationFailure`); the consumer shows its failure state with the settings shortcut.
- **No fix in time:** the current-position request has a 12-second time limit (`AppDurations.s12`); a timeout is logged by the service and becomes a `LocationFailure`.
- **Plugin errors:** raw exceptions become a typed failure (`PermissionFailure` for permission checks/requests, `LocationFailure` for a position or stream, `GeneralFailure` for settings) and are logged once. Raw errors on the position stream are converted the same way.
- **Existing `Failure` from below:** passed through unchanged and not logged again (one owner per error), including on the stream.
- **Heading:** `LocationFix.heading` is optional; the geolocator adapter returns it only when `Position.hasHeading` is true, otherwise `null` (never the `0.0` placeholder).
- **Settings cannot open:** `openAppSettings()` returns `GeneralFailure` when `permission_handler` reports that the settings screen was not opened.
- **No visual surface:** the permission, denied and settings screens belong to Qibla; there is nothing to screenshot for this service.

## Decisions

### D-001: Shared location service extracted from Qibla
- **Decision:** Move location access out of the Qibla feature into a shared service that Qibla and future prayer-time features consume.
- **Reason:** Developer decision on 2026-11-28; location is needed by more than one feature. [Confirmed]
- **Rejected alternatives:** Duplicating the location repository in every feature that needs it.
- **Date:** 2026-11-28
- **Status:** Active

### D-002: Fresh location on every request
- **Decision:** Never return a stored location; fetch a new GPS reading each time a consumer asks.
- **Reason:** Developer decision on 2026-11-28; Qibla already behaves this way and prayer times need a current position. [Confirmed]
- **Rejected alternatives:** Caching the last known location and reusing it across sessions.
- **Date:** 2026-11-28
- **Status:** Active

### D-003: Keep the Qibla permission UX
- **Decision:** Reuse the Qibla check → rationale → request → denied-with-settings pattern for the shared service.
- **Reason:** The pattern is already organized and familiar to the developer. [Confirmed]
- **Rejected alternatives:** Showing the system prompt without an in-app explanation.
- **Date:** 2026-11-28
- **Status:** Active

### D-004: Typed failures and one logger at the service boundary
- **Decision:** Convert raw plugin exceptions into typed `Failure`s inside `LocationServiceImpl` (one-shot calls and the position stream) and log them there once; upper layers pass existing `Failure`s through without logging again.
- **Reason:** Developer-approved review decision on 2026-12-07: consumers must never handle raw plugin exceptions, and each error is logged exactly once. [Confirmed]
- **Rejected alternatives:** Leaving `watchLocation()` raw and making every consumer wrap and log stream errors.
- **Date:** 2026-12-07
- **Status:** Active

## Verification

- Unit tests cover every `LocationServiceImpl` method, including the stream error mapping (`flutter test test/core/services/location` passes, 2026-12-07).
- Qibla delegation is covered by `test/features/qibla/data/data_sources/location_local_data_source_impl_test.dart` and `test/features/qibla/data/repositories/qibla_repository_impl_test.dart`.
- The `integration_test/` suite was removed from the repository; the Qibla flows that covered this service end to end are tracked in `docs/backlog.md`.

## Notes

- No new screenshots were captured because the permission screens are unchanged; the existing Qibla screenshots live under `screenshots/qibla/` and are documented in `docs/modules/features/qibla/README.md`.

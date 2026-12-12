# Spec: Location

> **Status:** In progress
> **Created:** 2026-11-28
> **Revised:** 2026-12-07 - follow-up review decisions implemented (nullable heading, settings-open failure, typed stream errors, neutral shared constant names). The developer set the README status to `In development` on the same date; no requirement checkbox changed. Status history: Production confirmed 2026-11-28; reopened 2026-12-07 with the README reset.
> **Note:** This is a shared service, not a user-facing feature. The Qibla feature and future prayer-time features must use this service instead of implementing their own location access. Approved by the developer on 2026-11-28 after testing on a real device (`SM A226B`).

## Goal
Let every feature get the user's current location, with a clear permission flow, from one shared service - so Qibla and future prayer-time features always work from the same fresh, typed location result.

---

## Part 1: Permission flow

- [x] Before requesting location permission, the app shows a short screen that explains why it is needed and what the user must do.
- [x] When permission is denied, the app shows clear steps and offers a button that opens the system settings.
- [x] The permission flow follows the same pattern already used by the Qibla feature.
- [x] The app checks permission status before every location request.
- [x] The app rechecks permission automatically when the user returns from system settings.

---

## Part 2: Fresh location

- [x] Every location request returns the device's current GPS location.
- [x] The service never returns a previously saved location to a consumer.
- [x] The service does not store the user's location.
- [x] Each result includes latitude, longitude, heading when available, and the time it was taken.
- [x] The service reports a failure when the device location cannot be determined.
- [x] The service reports a failure when location services are turned off.
- [x] Errors travel to the consumer as a typed result, not a raw exception.

---

## Part 3: Consumption by features

- [x] The Qibla feature obtains its location through this shared service.
- [x] The Qibla feature requests a fresh location every time its screen opens.
- [x] Future prayer-time features can obtain a current location through the same service.
- [x] Consumers do not access the location plugin directly.

---

## Part 4: Quality assurance

- [x] Verify that unit tests cover `LocationServiceImpl` and `GeolocatorLocationPlatform` (including heading mapping); the contract and value-object files (`location_platform.dart`, `location_fix.dart`) have no direct test and are covered indirectly.
- [ ] A full integration test suite covers permission, success, denial, service-off and no-fix flows.
- [ ] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every location-related screen and state, including dialogs and bottom sheets.
- [ ] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every location-related screen and state.
- [x] Verify the service on a real device after the extraction from Qibla.
- [x] Verify that Qibla still recalculates direction on a fresh location each time it opens.
- [x] No new screenshots are captured because the permission screens are unchanged; the existing Qibla permission-state screenshots under `screenshots/qibla/` are referenced from `docs/modules/services/location/README.md` instead.
- [ ] Capture screenshots for every location-related screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/location/` at the repository root. (No screen belongs to this service; the permission screens are Qibla's.)
- [ ] Organize and reference the location screenshots in the root `README.md` and `docs/modules/services/location/README.md`. (Nothing to reference while the service has no visual surface.)
- [x] Review all related docs and READMEs before closing the service.

### Integration Tests (proposed)

- Covered indirectly by the Qibla feature integration tests (none currently in the repository; tracked in `docs/backlog.md`).

### Screenshots (expected)

- None: the service has no visual surface. The permission, denied and settings screens belong to the Qibla feature and are listed in `docs/modules/features/qibla/spec.md`.

---

## Out of Scope

Decided by the developer; not part of this spec for now.

- A saved or manually entered location.
- Continuous background location tracking.
- Geocoding or address lookup.
- A map view.

## Open Questions

The Goal was adopted from proposal 1 (2026-12-12, developer instruction). The other proposed phrasing was not adopted:

- **Goal (adopted from proposal 1, 2026-12-12, developer instruction):** Let every feature get the user's current location, with a clear permission flow, from one shared service - so Qibla and future prayer-time features always work from the same fresh, typed location result.
- **Goal (proposal 2, not adopted):** Give the app one trusted source of location access: a single permission flow and a single place where location errors are handled, shared by Qibla and future prayer-time features.

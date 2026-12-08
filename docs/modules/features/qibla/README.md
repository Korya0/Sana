# Qibla

> **Last reviewed:** 2026-12-07
> **Status:** In development
> **Approved:** Confirmed in production by the developer on 2026-11-28 after the shared location-service extraction and device testing.
> **Status note:** Reopened as `In development` by the developer on 2026-12-07 for the review fixes (lifecycle, recalculation guard, neutral heading message, semantics); the approval line above is kept as history.

## Purpose & Scope

- **Goal:** Let users find the direction of the Qibla from their exact current location with a compass, fully offline and without an account, and know clearly when they are facing it.
- **Out of scope:** Camera view with a Qibla arrow (AR), map with a line to the Kaaba, home-screen widget, sound or vibration when facing, saved or manually chosen location, a settings screen for Qibla, an offline notice or banner, a separate loading screen, a bottom details card (distance, bearing, phone heading, angular difference), alternative direction formulas, showing the location name, manual permission steps instead of a settings button, showing the Qibla degrees on devices without a compass, and the emulator test panel. The in-app help is a dialog, not a separate instructions screen.

## Sources of Truth

- `lib/features/qibla/domain/repositories/qibla_repository.dart`
- `lib/features/qibla/data/repositories/qibla_repository_impl.dart`
- `lib/features/qibla/presentation/cubits/qibla/qibla_cubit.dart`
- `lib/features/qibla/presentation/views/qibla_view.dart`
- `lib/core/router/app_router.dart`

## Glossary

| Term | Meaning |
|------|---------|
| Qibla direction | Direction from user's location to the Kaaba, measured in degrees from true north (0-360). |
| True north | Geographic north pole direction, calculated from GPS coordinates. |
| Facing tolerance | 6 degrees — within this range, the app shows the `AppStrings.qiblaFacing` confirmation message. |
| Kaaba coordinates | 21.4225, 39.8262 (Makkah, Saudi Arabia). |

## Architecture & Flow

```mermaid
flowchart LR
  subgraph Presentation
    V[QiblaView] --> C[QiblaCubit]
  end
  subgraph Domain
    C --> UC[Use Cases] --> IR[QiblaRepository]
  end
  subgraph Data
    IR --> RImpl[QiblaRepositoryImpl]
    RImpl --> LDS[LocationLocalDataSourceImpl<br/>geolocator]
    RImpl --> CDS[CompassLocalDataSourceImpl<br/>sensors_plus]
  end
```

## State & UI

- **States:** sealed `QiblaState` variants: `QiblaInitial` → `QiblaPermission` → `QiblaLoading` → `QiblaCompass` / `QiblaDenied` / `QiblaFailed` / `QiblaUnsupported`. The view switches on the state type.
- **Skeleton loading:** The loading state (`QiblaLoadingSkeleton`) uses a custom `ShaderMask` shimmer sweep over placeholder blocks matching the exact `QiblaMessageCard` height (via a hidden `Visibility(visible: false, maintainSize: true)` copy) and compass-dial geometry matching `QiblaCompassDial`, skipping animation when `context.shouldReduceMotion` is `true`. `AppFadeThroughSwitcher` cross-fades between states over `200ms`.
- **Message card:** Single card at the top shows current action (turn left/right, remaining degrees, facing confirmation, low accuracy, level guidance) with a leading vertical status bar (start/right in RTL, next to the leading indicator) in grey, red, or the brand color, that fills bottom-to-top over 400ms on state changes. The leading slot (start/right in RTL) cross-fades in 180ms between remaining degrees, a checkmark (scaling 80%→100% in 200ms when facing), and a red error icon. Message text cross-fades in 180ms and is throttled to change at most once every 300ms; titles use similar lengths so card height stays consistent without hardcoding [Inferred]. Entering either the facing (`success`) or warning (`error`) state triggers `AppHaptics.doubleTapImpact()` once. Until the compass reports a heading, the card shows a neutral waiting message and a compass icon instead of a turn direction and a misleading `0°`.
- **Compass dial:** Fixed brand-colored ring with `CompassKaabaIcon` anchored at the top and uniform dimmed ticks around the ring. From any starting angle, ticks ahead of the needle toward the Kaaba light up in the brand color while turning in the right direction, and fade back to their default dim color if the user turns away. No cardinal direction labels. The dial exposes one screen-reader label (`AppStrings.qiblaCompassSemantics`); the painted ticks, needle and Kaaba badge are decorative and are not announced separately.
- **Facing confirmation:** Within the facing tolerance (see Glossary), the card shows `AppStrings.qiblaFacing`, the checkmark scales in, the side bar fills with brand color, and `AppHaptics.doubleTapImpact()` triggers once.
- **Help dialog (`QiblaHelpDialog`):** 3-step illustrated dialog (`_FlatPhoneIllustration`, `_RotatingPhoneIllustration`, `_FacingPhoneIllustration`) shown automatically on first entry into `QiblaCompass` and on demand from the app bar info icon (`AppIcons.info`). All animations respect `context.shouldReduceMotion`.
- **Visual style:** Night mode uses a black background with gold brand accents; no glow or bloom is used. The message card keeps a consistent surface across states — its leading indicator, title color, and leading status bar reflect the current state.

## Data & Storage

- **No location persistence:** Location is fetched from GPS every time the screen opens and watched while it stays open; nothing is saved.
- **Help dialog persistence:** `AppStorageKeys.qiblaHelpSeen` (`qibla_help_seen`) in `AppKeyValueStore` tracks whether `QiblaHelpDialog` has been auto-shown on first compass entry; afterwards it opens from the app bar `AppIcons.info` button.
- **Kaaba coordinates:** Hardcoded (21.4225, 39.8262).

## Edge Cases & Limitations

- **No compass sensor:** On entering the screen the check reports no compass sensor, so the Qibla screen immediately shows the `unsupported` state explaining the device does not support the compass sensor (`lib/features/qibla/domain/use_cases/check_compass_sensor_use_case.dart`). The Settings shortcut does not pre-check support — see Tech Debt.
- **Permission denied:** Screen shows a button to open app settings plus numbered steps (open settings → permissions → location → allow → return); tracking resumes automatically when I return (`lib/features/qibla/domain/use_cases/open_app_settings_use_case.dart`).
- **Location failure (permission granted but no fix):** Screen shows two numbered steps (enable Location from the notification shade and return, or open location settings, enable it, and return) plus a button to open location settings; the direction is recalculated automatically on return (`lib/features/qibla/domain/use_cases/open_location_settings_use_case.dart`).
- **Low compass accuracy:** Message card shows the low-accuracy title with the shared flat-surface/metals guidance (`AppStrings.qiblaFlatSurfaceGuidance`); no calibration button or bottom sheet (`lib/features/qibla/presentation/widgets/message_card.dart`). The tone color is red (warning treated as error).
- **Phone not level:** Message card shows the same shared `AppStrings.qiblaFlatSurfaceGuidance` text with a "place the phone flat" title (`lib/features/qibla/presentation/widgets/message_card.dart`). Tone color is red.
- **Offline:** Feature works fully offline; no offline notice or banner shown.
- **Returning from settings:** Permission is rechecked when the app resumes; if granted, tracking restarts automatically without an extra tap (`lib/features/qibla/presentation/cubits/qibla/qibla_cubit.dart`).
- **App in the background:** Compass and location subscriptions are cancelled while the app is `paused` or `hidden`; on resume the same permission recheck path restarts tracking (or shows the denied state). Nothing is emitted while pausing, so the last compass state stays visible underneath.
- **Overlapping location updates:** Only one direction recalculation runs at a time; a location event that arrives while a calculation is in flight is dropped (the next event recalculates). This prevents an older, slower result from overwriting a newer one.
- **Heading not available:** When the compass has not produced a heading yet, `QiblaCompass.guidanceTitle`/`guidanceSubtitle` return the neutral waiting strings and the card's leading slot shows a compass icon instead of `0°` (`lib/features/qibla/presentation/cubits/qibla/qibla_state.dart`).
- **No scrolling on fitting state screens:** The permission, denied, failed and unsupported states no longer scroll when all content fits. `SliverLayoutBuilder` passes `remainingPaintExtent` as `fillHeight` to `AppStateView`; previously the full-screen height double-counted the app bar and produced 56–103px of extra scroll (`docs/rules/ui/05_scroll.md`).

## Decisions

### D-001: Great Circle Bearing for Qibla calculation
- **Decision:** Use Great Circle Bearing formula from user's GPS location to Kaaba coordinates.
- **Reason:** Standard formula for Qibla direction, works offline without external APIs. [Inferred]
- **Rejected alternatives:** Rhumb line (less accurate for long distances), external API (conflicts with offline priority).
- **Date:** unknown
- **Status:** Unconfirmed

### D-002: North True (True North) for direction
- **Decision:** Calculate direction from true north, not magnetic north.
- **Reason:** GPS coordinates inherently use true north; no need for magnetic declination correction. [Inferred]
- **Rejected alternatives:** Magnetic north (requires declination data, adds complexity).
- **Date:** unknown
- **Status:** Unconfirmed

### D-003: Single screen with multiple states
- **Decision:** One QiblaView handles all states (permission, loading, compass, denied, failed, unsupported) instead of separate screens.
- **Reason:** Simpler navigation, matches the emulator design, reduces route complexity. [Inferred]
- **Rejected alternatives:** Separate route per state (more routes, more complexity).
- **Date:** unknown
- **Status:** Unconfirmed

### D-004: No bottom nav tab for Qibla
- **Decision:** Qibla is a standalone route (`/qibla`) pushed from the Settings screen, not a tab in the bottom navigation bar.
- **Reason:** Qibla is accessed temporarily from Settings, not a main app section. Pushing it keeps the previous screen underneath so back returns there. [Inferred]
- **Rejected alternatives:** Bottom nav tab (would make Qibla a primary section), `go` navigation (would drop the stack and send back to Home).
- **Date:** unknown
- **Status:** Unconfirmed

### D-005: Kaaba icon via the AppIcons token
- **Decision:** Use the `AppIcons.kaaba` token (which maps to `FlutterIslamicIcons.solidKaaba` in `lib/core/theme/icons/app_icons.dart`).
- **Reason:** No new asset file needed; consistent with the existing icon tokens. [Inferred]
- **Rejected alternatives:** Custom SVG asset (requires adding an asset to pubspec.yaml).
- **Date:** unknown
- **Status:** Unconfirmed

### D-006: Skeleton renders the real success widget
- **Decision:** `QiblaLoadingSkeleton` puts the real `QiblaCompassContent` with a dummy state inside `Skeletonizer`, matching the azkar skeletons.
- **Reason:** Pixel-perfect match with the loaded screen; the skeleton follows any UI change automatically. [Inferred]
- **Rejected alternatives:** Hand-built placeholder widgets that can drift from the real layout.
- **Date:** 2026-11-23
- **Status:** Superseded by D-013

### D-013: Custom ShaderMask skeleton matching real card height
- **Decision:** Replace `Skeletonizer` in `QiblaLoadingSkeleton` with a custom `ShaderMask` shimmer sweep over a `Visibility(visible: false, maintainSize: true)` `QiblaMessageCard` + custom dial painter, and wrap state transitions in `AppFadeThroughSwitcher` (`200ms` cross-fade).
- **Reason:** Matches the redesigned message card and compass dial geometry cleanly while respecting `context.shouldReduceMotion`. [Confirmed]
- **Rejected alternatives:** Keeping `Skeletonizer` over the new animated `QiblaMessageCard` and `CustomPaint` dial.
- **Date:** 2026-12-04
- **Status:** Active

### D-007: Message tone colors — warning counts as error
- **Decision:** Guidance tone drives the message color: success = brand gold, low accuracy / not flat = error red (warnings treated as errors), normal = neutral.
- **Reason:** Developer decision on 2026-11-23 to distinguish error from success at a glance. [Confirmed]
- **Rejected alternatives:** Single neutral color for every guidance state.
- **Date:** 2026-11-23
- **Status:** Active

### D-008: One shared flat-surface/metals guidance message
- **Decision:** Low accuracy and not-flat states use the same `AppStrings.qiblaFlatSurfaceGuidance` text; only the title differs.
- **Reason:** Developer decision on 2026-11-23 — the single sentence is clearer than two near-duplicate wordings. [Confirmed]
- **Rejected alternatives:** Two separate description strings with slightly different wording.
- **Date:** 2026-11-23
- **Status:** Active

### D-009: Text-driven message-card height
- **Decision:** The card has no fixed height; content is unbounded and padding is `AppSize.p20`.
- **Reason:** Developer decision on 2026-11-23 — the text controls the card so guidance is never clipped, with slightly larger base padding than before. [Confirmed]
- **Rejected alternatives:** A fixed `minHeight` (tried and reverted), or `maxLines` + ellipsis.
- **Date:** 2026-11-23
- **Status:** Active

### D-010: Qibla route declared inline in app_router
- **Decision:** A single `GoRoute` for Qibla lives in `app_router.dart`; no `qibla_router.dart` file.
- **Reason:** Developer decision on 2026-11-23 — one screen does not justify a separate router file. [Confirmed]
- **Rejected alternatives:** A `lib/features/qibla/router/qibla_router.dart` exposing `qiblaRoutes` (deleted).
- **Date:** 2026-11-23
- **Status:** Active

### D-011: Integration tests inject a fake repository via GetIt
- **Decision:** `integration_test/qibla_harness.dart` registers a controllable `QiblaRepository` fake through `sl`; the real router, view and cubit still run on the device.
- **Reason:** The real device cannot programmatically grant location permission or produce a GPS fix for every scenario; injection keeps every branch deterministic. [Inferred]
- **Rejected alternatives:** Mocking the platform channels, or driving only the real happy path.
- **Date:** 2026-11-23
- **Status:** Unconfirmed

### D-012: Pass the sliver's remaining extent into state views
- **Decision:** `QiblaView` reads `remainingPaintExtent` with `SliverLayoutBuilder` and forwards it as `fillHeight` to every `AppStateView` (which replaced `AppPermissionState` and the feature-local `QiblaStateContent`); `AppStateView` keeps the full-screen height as its default for other callers.
- **Reason:** Developer decision on 2026-11-24 — the full-screen `minHeight` double-counted the app bar inside `SliverFillRemaining`, making static screens scrollable and letting the floating app bar scroll away. [Confirmed]
- **Rejected alternatives:** `LayoutBuilder` inside the sliver (throws `LayoutBuilder does not support returning intrinsic dimensions`), removing `SingleChildScrollView` entirely (long guidance text would overflow).
- **Date:** 2026-11-24
- **Status:** Active

## Tech Debt / Incomplete

- Compass heading uses a circular low-pass filter over the magnetometer reading (`AppConstants.qiblaHeadingSmoothing025`); its tuning may still need real-device validation.
- Facing tolerance (see Glossary) was set by developer decision and may still need adjustment based on real device testing.
- Turning location service off while the compass is open keeps the last calculated bearing until the screen is reopened (accepted; the compass is normally opened fresh).
- The Settings shortcut should check compass-sensor support the same way the `unsupported` state does — enable the card when the device has a sensor, disable it otherwise. Not applied yet because the Settings shortcut is a temporary entry.
- The `integration_test/qibla_harness.dart` described in D-011 no longer exists because the integration suite was removed from the repository; `docs/PLAN.md` tracks restoring it.

## Verification
- Unit/widget coverage: every Qibla feature file has tests; `flutter test test/features/qibla` passes (2026-12-07).
- Device check: the full flow was verified on a real Android device (`SM A226B`) on 2026-11-23.
- Integration flows: the `integration_test/` suite was removed from the repository; a per-feature integration suite is tracked in `docs/PLAN.md`.
- `flutter analyze` on the Qibla code and tests: no issues (2026-12-07).

## Screenshots

Full gallery: [`screenshots/qibla/`](../../../../screenshots/qibla/). App frames are named after the screen/state and suffixed `_light` or `_dark`; OS-level dialogs in `qibla_system/` have no theme suffix because the system controls their appearance. The help dialog pages and the turn-left state are not captured yet; their expected files are listed in [`spec.md`](spec.md).

<div align="center">
  <table>
    <tr>
      <td align="center"><b>Loading — light</b><br><img src="../../../../screenshots/qibla/qibla_loading/loading_light.jpg" width="170"></td>
      <td align="center"><b>Loading — dark</b><br><img src="../../../../screenshots/qibla/qibla_loading/loading_dark.jpg" width="170"></td>
      <td align="center"><b>Permission — light</b><br><img src="../../../../screenshots/qibla/qibla_permission/permission_light.jpg" width="170"></td>
      <td align="center"><b>Permission — dark</b><br><img src="../../../../screenshots/qibla/qibla_permission/permission_dark.jpg" width="170"></td>
    </tr>
    <tr>
      <td align="center"><b>Permission sheet — light</b><br><img src="../../../../screenshots/qibla/qibla_permission/permission_sheet_light.jpg" width="170"></td>
      <td align="center"><b>Permission sheet — dark</b><br><img src="../../../../screenshots/qibla/qibla_permission/permission_sheet_dark.jpg" width="170"></td>
      <td align="center"><b>Denied — light</b><br><img src="../../../../screenshots/qibla/qibla_denied/denied_light.jpg" width="170"></td>
      <td align="center"><b>Denied — dark</b><br><img src="../../../../screenshots/qibla/qibla_denied/denied_dark.jpg" width="170"></td>
    </tr>
    <tr>
      <td align="center"><b>No sensor — light</b><br><img src="../../../../screenshots/qibla/qibla_unsupported/unsupported_light.jpg" width="170"></td>
      <td align="center"><b>No sensor — dark</b><br><img src="../../../../screenshots/qibla/qibla_unsupported/unsupported_dark.jpg" width="170"></td>
      <td align="center"><b>Location failure — light</b><br><img src="../../../../screenshots/qibla/qibla_location_failure/location_failure_light.jpg" width="170"></td>
      <td align="center"><b>Location failure — dark</b><br><img src="../../../../screenshots/qibla/qibla_location_failure/location_failure_dark.jpg" width="170"></td>
    </tr>
    <tr>
      <td align="center"><b>Turn — light</b><br><img src="../../../../screenshots/qibla/qibla_compass/turn_right_light.jpg" width="170"></td>
      <td align="center"><b>Turn — dark</b><br><img src="../../../../screenshots/qibla/qibla_compass/turn_right_dark.jpg" width="170"></td>
      <td align="center"><b>Facing — light</b><br><img src="../../../../screenshots/qibla/qibla_compass/facing_light.jpg" width="170"></td>
      <td align="center"><b>Facing — dark</b><br><img src="../../../../screenshots/qibla/qibla_compass/facing_dark.jpg" width="170"></td>
    </tr>
    <tr>
      <td align="center"><b>Low accuracy — light</b><br><img src="../../../../screenshots/qibla/qibla_compass/low_accuracy_light.jpg" width="170"></td>
      <td align="center"><b>Low accuracy — dark</b><br><img src="../../../../screenshots/qibla/qibla_compass/low_accuracy_dark.jpg" width="170"></td>
      <td align="center"><b>Not flat — light</b><br><img src="../../../../screenshots/qibla/qibla_compass/not_flat_light.jpg" width="170"></td>
      <td align="center"><b>Not flat — dark</b><br><img src="../../../../screenshots/qibla/qibla_compass/not_flat_dark.jpg" width="170"></td>
    </tr>
    <tr>
      <td align="center"><b>Android location settings</b><br><img src="../../../../screenshots/qibla/qibla_system/location_service_settings.jpg" width="170"></td>
      <td align="center"><b>Android app permissions</b><br><img src="../../../../screenshots/qibla/qibla_system/app_permissions_settings.jpg" width="170"></td>
      <td align="center"><b>Android location permission</b><br><img src="../../../../screenshots/qibla/qibla_system/location_permission_settings.jpg" width="170"></td>
      <td align="center"><b>Android permission dialog</b><br><img src="../../../../screenshots/qibla/qibla_system/location_permission_dialog.jpg" width="170"></td>
    </tr>
  </table>
</div>


# Spec: Qibla

> **Status:** Production (confirmed 2026-11-28)
> **Created:** 2026-11-21
> **Revised:** 2026-11-28 - location access was extracted into the shared service in `docs/modules/services/location/spec.md`; approved by the developer after testing on a real device (`SM A226B`) with 836 unit/widget tests and 11 integration tests passing. Previously revised 2026-11-23 (implementation verified on device, screenshots captured and referenced from both READMEs), 2026-11-22 (alignment with the final implementation) and 2026-11-21 (after reviewing the interactive UI emulator with the developer).
> **Reviewed:** 2026-12-07 - integration/screenshot checklists added; lifecycle, single-recalculation, neutral-heading and compass-semantics requirements added from the developer-approved review decisions.
> **Note:** Requirements were agreed section by section with the developer in chat on 2026-11-21, then ordered so that foundations come first (Part 1), then the Qibla screen (Part 2), then Quality assurance (Part 3). The additions the AI proposed to complete agreed behavior (loading state, permission and sensor failure messages, level/flat guidance) were approved by the developer on 2026-11-21. The revision of the same day reshaped the screens after the developer reviewed the emulator. Working fully offline is the top priority of this feature. On 2026-11-23 the developer confirmed the implemented behavior works correctly on a real device and approved closing the feature; it was re-confirmed on 2026-11-28 after the shared location service extraction (see the header).

## Goal
Let users find the direction of the Qibla from their exact current location with a compass, fully offline and without an account, and know clearly when they are facing it.

---

## Part 1: Foundation (offline, location, and calculation)

### Offline
- [x] The Qibla feature works fully without an internet connection, with no download step after installing the app.
- [x] The screen does not show any offline notice or banner.

### Location & permission
- [x] Every time I open the Qibla screen, the app gets my exact current location using GPS and calculates the direction again.
- [x] The direction is calculated again when my location changes while the screen is open.
- [x] The app asks for location permission only when it is needed. Before the system prompt, a short screen tells me to tap the allow action and then choose "Allow while using the app" (a title and two short steps). I can leave with the app bar back button instead.
- [x] The location icon on the permission, denied, and failure screens is shown without a circle around it.

### Loading & location failure
- [x] While my location is being determined, the screen shows the Qibla screen itself as a skeleton: the same layout, sizes, spacing, and positions as the loaded screen, with placeholders in place of the content that changes. There is no separate loading screen.
- [x] When the location is determined, the skeleton is replaced directly by the loaded screen, with no success dialog or message.
- [x] If location permission is denied, the screen offers a button that opens the app's settings and shows short numbered steps for the path: open settings → permissions → location → allow → return. It automatically resumes when I return after granting permission, without an extra tap.
- [x] If the permission is granted but the location cannot be determined, the screen shows two numbered steps (enable Location from the notification shade and return, or open location settings, enable it, and return) and a button that opens the device's location settings. The direction is recalculated automatically when I return.

### Calculation & appearance
- [x] The Qibla direction is calculated on the device from my location to the Kaaba, for any place in the world.
- [x] The direction is measured from true north, not magnetic north.
- [x] The screen follows the app-wide day or night mode.

---

## Part 2: Qibla screen (compass and guidance)

### Direction information
- [x] The message card communicates the current action: turn right/left and the remaining angle, facing confirmation, low compass accuracy, or phone-level guidance.
- [x] Do not show a bottom details card, distance, Qibla bearing, phone heading, or a separate angular-difference readout - the top message card is the single place for all live guidance.

### Layout
- [x] The screen has two parts from top to bottom: a message card and the compass in the middle.
- [x] The message card keeps the same surface, background, and border in every state. Both the title and the message are unbounded, so the card height is driven entirely by the text and the guidance is never clipped. Its message content changes to tell me what to do now: which way to turn and how many degrees remain, facing confirmation, low accuracy, or hold-level guidance; its tone color distinguishes success (gold) from warning/error (red).

### Compass
- [x] A circular compass turns with the direction my phone is facing, with a fixed pointer at its top edge.
- [x] In night mode, the compass markings and center details are white in the normal state; on facing confirmation they turn yellow.
- [x] A Kaaba icon marks the Qibla direction on the compass rim, joined by a line to a very small circle at the center of the compass, instead of a plain arrow. The center shows no number.
- [x] The compass moves smoothly, without distracting jitter.

### Sensors and accuracy
- [x] If the compass sensor accuracy is low or there is magnetic interference, the message card says the compass accuracy is low and asks me to place the phone on a level surface away from metals so the reading is accurate. It is a message only - no calibration button or bottom sheet.
- [x] If the phone is not held level enough for a reliable reading, the message card asks me to place the phone on a level surface away from metals (for example AirPods).
- [x] The app checks that the device has a compass sensor when the Qibla screen is entered. If it has none, the screen shows the `unsupported` state with a message explaining that the device does not support the compass sensor, so the feature cannot be used.
- [x] If the Qibla screen is reached on a device with no compass sensor anyway, an error screen shows the same message. The screen does not show the Qibla direction in degrees in this case.

### Facing confirmation
- [x] When my phone points toward the Qibla within 6 degrees, compass details change to yellow; do not use a glow or bloom effect.
- [x] When my phone points toward the Qibla within 6 degrees, the message card shows the `AppStrings.qiblaFacing` confirmation message without changing its background, border, or surface style.

### Lifecycle & accessibility (post-production review, 2026-12-07)
- [x] While the app is in the background, compass and location updates stop; when I return, tracking resumes automatically or the current permission/denied state is shown.
- [x] A location update that arrives while the direction is being recalculated does not start a second calculation, so an older result cannot overwrite a newer one.
- [x] Before the compass reports a heading, the message card shows a neutral waiting message and no `0°` turn.
- [x] The compass is announced to screen readers with one label; decorative parts (Kaaba badge, ticks, needle) are not announced separately.

---

## Part 3: Quality assurance
- [x] Verify that every Qibla feature file has complete unit and widget test coverage.
- [x] A full integration test suite covers the complete Qibla feature flows.
- [x] Verify the accuracy of the Qibla direction and the distance against trusted reference values for several locations around the world.
- [x] Verify that the loading skeleton matches the loaded compass screen exactly in layout, sizes, and spacing.
- [x] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every Qibla screen and state, including dialogs and bottom sheets.
- [x] Verify complete animation and motion behavior, including the compass movement, the skeleton, and transitions, across every Qibla screen and state.
- [x] Capture screenshots for every Qibla screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/qibla/` at the repository root.
- [x] Organize and reference the Qibla screenshots in the root `README.md` and `docs/modules/features/qibla/README.md`.
- [x] Review all related docs and READMEs before closing the feature.

### Integration Tests (proposed)
Only the critical journeys; unchecked until they exist and run on a device.
- [ ] First open without permission: rationale screen → allow → compass appears, with no success dialog.
- [ ] Deny permission: denied steps → grant in app settings → return → tracking resumes without an extra tap.
- [ ] Permission granted but location off: failure steps → enable location → return → direction recalculates.
- [ ] No compass sensor: the unsupported state explains the limit; Back returns to the previous screen.
- [ ] Turn guidance: turning right/left updates the remaining degrees; within 6° the facing message appears.
- [ ] Low compass accuracy: the warning message replaces the turn guidance.
- [ ] Phone not level: the flat-surface guidance appears.
- [ ] Location changes while the compass is open: the direction updates without reopening the screen.
- [ ] Background and return: sensor updates stop while the app is away and the compass resumes on return.
- [ ] Help dialog: auto-shown once on the first compass entry, reopened from the info icon, 3 pages advance and close.
- [ ] Offline: direction and compass keep working with no offline notice.
- [ ] Dark mode: every state follows the app theme.

### Screenshots (expected)
App states use `_light` / `_dark`; OS-owned screens have no theme suffix. Existing captures are `.jpg`; the entries below follow the `screenshots/<feature>/<screen>_<state>_<light|dark>.png` convention and replace them when re-taken.
- [ ] `screenshots/qibla/qibla_loading/loading_light.png`
- [ ] `screenshots/qibla/qibla_loading/loading_dark.png`
- [ ] `screenshots/qibla/qibla_permission/permission_light.png`
- [ ] `screenshots/qibla/qibla_permission/permission_dark.png`
- [ ] `screenshots/qibla/qibla_permission/permission_sheet_light.png`
- [ ] `screenshots/qibla/qibla_permission/permission_sheet_dark.png`
- [ ] `screenshots/qibla/qibla_denied/denied_light.png`
- [ ] `screenshots/qibla/qibla_denied/denied_dark.png`
- [ ] `screenshots/qibla/qibla_location_failure/location_failure_light.png`
- [ ] `screenshots/qibla/qibla_location_failure/location_failure_dark.png`
- [ ] `screenshots/qibla/qibla_unsupported/unsupported_light.png`
- [ ] `screenshots/qibla/qibla_unsupported/unsupported_dark.png`
- [ ] `screenshots/qibla/qibla_compass/facing_light.png`
- [ ] `screenshots/qibla/qibla_compass/facing_dark.png`
- [ ] `screenshots/qibla/qibla_compass/turn_right_light.png`
- [ ] `screenshots/qibla/qibla_compass/turn_right_dark.png`
- [ ] `screenshots/qibla/qibla_compass/turn_left_light.png`
- [ ] `screenshots/qibla/qibla_compass/turn_left_dark.png`
- [ ] `screenshots/qibla/qibla_compass/low_accuracy_light.png`
- [ ] `screenshots/qibla/qibla_compass/low_accuracy_dark.png`
- [ ] `screenshots/qibla/qibla_compass/not_flat_light.png`
- [ ] `screenshots/qibla/qibla_compass/not_flat_dark.png`
- [ ] `screenshots/qibla/qibla_compass/waiting_heading_light.png`
- [ ] `screenshots/qibla/qibla_compass/waiting_heading_dark.png`
- [ ] `screenshots/qibla/qibla_help/help_flat_light.png`
- [ ] `screenshots/qibla/qibla_help/help_flat_dark.png`
- [ ] `screenshots/qibla/qibla_help/help_rotate_light.png`
- [ ] `screenshots/qibla/qibla_help/help_rotate_dark.png`
- [ ] `screenshots/qibla/qibla_help/help_facing_light.png`
- [ ] `screenshots/qibla/qibla_help/help_facing_dark.png`
- [ ] `screenshots/qibla/qibla_system/location_permission_dialog.png`
- [ ] `screenshots/qibla/qibla_system/location_permission_settings.png`
- [ ] `screenshots/qibla/qibla_system/app_permissions_settings.png`
- [ ] `screenshots/qibla/qibla_system/location_service_settings.png`

---

## Shared location service phase (completed 2026-11-28)

Completed and approved by the developer. Defined in `docs/modules/services/location/spec.md`.

- [x] Location access is extracted from the Qibla feature into the shared service.
- [x] Qibla consumes that service and still requests a fresh location every time the screen opens.
- [x] Qibla does not persist or reuse a saved location after the extraction.

---

## Out of Scope
Decided by the developer; not part of this spec for now.
- Camera view with a Qibla arrow (augmented reality) (not now).
- Map with a line to the Kaaba (needs internet, which conflicts with the offline priority).
- Home-screen widget or quick shortcut for the Qibla (not now).
- Alternative direction formulas such as great circle versus rhumb line (not now).
- Vibration or sound when facing the Qibla (visual confirmation only).
- A bottom details card with distance, bearings, phone heading, or angular difference (removed; the top message card is sufficient).
- A saved or manually chosen location for the Qibla (the location is taken from GPS every time).
- Showing the name of my location (not needed).
- A settings screen for the Qibla.
- An offline notice or banner (the feature works offline, so no explanation is needed).
- A separate loading screen (the skeleton of the Qibla screen replaces it).
- A list of manual steps for enabling location permission (a button opens the settings instead).
- Showing the Qibla direction in degrees on devices with no compass sensor (the feature is not available there).
- The emulator test panel (scenario buttons, sensor sliders, city picker, display options) is a testing aid for the developer and is not part of the app.

## Open Questions - resolved at close (2026-11-23)
All four were assumptions proposed by the AI; on 2026-11-23 the developer approved the feature as implemented and these assumptions stood. They are kept as a historical record.
- **Location failure:** "location cannot be determined" = permission granted but GPS gives no fix (location service off or weak signal). The screen shows two steps and does not offer a manual location.
- **Kaaba icon:** `AppIcons.kaaba` (maps to `FlutterIslamicIcons.solidKaaba`) is the icon in use; no separate asset was supplied.
- **Sensor accuracy:** low accuracy = OS sensor accuracy status; magnetic interference is estimated when field strength leaves Earth's normal range. One "accuracy is low" message is shown without naming a cause.
- **Sensor check at entry:** the check lives in the Qibla screen's own `initialize()` - the screen shows the `unsupported` state on a device with no compass sensor. The Settings shortcut check is a known limitation in the README Tech Debt.


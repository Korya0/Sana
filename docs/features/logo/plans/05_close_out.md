# Plan 5: Screenshots, verification and feature lock

Serves spec Part 5. **No agent closes this plan or the feature.** Only the developer closes them, after he personally runs and ticks every scenario in the checklist below and gives explicit permission. **This plan goes last:** it needs Plans 1, 2 and 3 merged.

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 first, then Plans 1, 2 and 3 (independent of each other), then Plan 5 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it, and never close the plan without his permission; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Plans 1, 2 and 3 are merged.

## Tasks

### B1: Screenshots
- **Serves:** Part 5.
- **Files:** `screenshots/logo/`.
- **Work:** Ask the developer for: launcher light and dark, app drawer, splash light and dark on Android 12+ and on Android 11 or older, notification light and dark (collapsed and expanded), the audio playback notification, the Settings app icon and the notification history, and the two SVGs. Name them `<screen>_<state>_<light|dark>.png`, replace the old ones, and reference them from the root `README.md` and this feature's `README.md`.
- **Verify:** Every file opens and matches its name.

### B2: Device matrix
- **Serves:** Part 5, all Parts.
- **Files:** none (verification only).
- **Work:** The scenario checklist below is the complete list; run it all. Summary of the main device checks, in order:
  1. Fresh install on Android 11 or older, Android 12, Android 13+ in light and dark: one light icon, the switch on the first pause, the splash, the notification icons.
  2. Update over the current Play build: the app is not removed, its data and reminders survive, the home screen keeps one icon, and the icon resolves on the first pause.
  3. `SM A226B` with Samsung One UI, plus a second launcher: the home-screen shortcut is kept, the icon position does not change, the app is not closed, the recents entry stays.
  4. Quran audio playing while the alias switches: playback and the media notification continue.
  5. A reminder scheduled before the update: it still fires, with the new icons after the first launch.
  6. Settings, app info, recents, the share sheet, the notification history and the Play listing: each shows the icon the Behavior matrix says it should.
  7. App data cleared, and a restore to a second device: the icon is light and corrects at the first pause.
- **Verify:** Every row passes, or the failure is written into the spec's Open Questions with what the user sees.

### B3: Feature lock (developer only)
- **Serves:** Part 5.
- **Files:** `docs/features/logo/spec.md`, `docs/features/logo/README.md`, root `README.md`.
- **Rule:** An agent never closes, locks or checks off this plan or the feature, and never ticks a scenario. Only the developer does, after he personally runs and ticks every scenario and gives explicit permission. Any unchecked scenario keeps the README status `In development`.
- **Work (after the developer's explicit permission only):** Check each requirement the developer verified, update `Last reviewed`, set the spec status, set the README status as he directs, and make sure the docs match the code. Leave the approved logo look unchanged.
- **Verify:** Every requirement maps to a ticked scenario with a device result; the developer's permission is recorded.

### B4: Build checks
- **Serves:** Part 5.
- **Files:** none.
- **Work:** `flutter analyze`, `flutter test`, the integration tests, `flutter build appbundle`, and a manifest check that exactly one launcher entry is enabled by default and that `@mipmap/ic_launcher` and `@drawable/ic_launcher_foreground` still exist in the build.
- **Verify:** All commands pass; the release bundle contains the two aliases and the static icons.

#### Build checks run by the agent (2026-12-04)
Recorded for the developer. Nothing here is a ticked scenario: every scenario below stays unchecked and the feature stays `In development` until the developer runs them.

| Check | Result |
|---|---|
| `flutter analyze` | No errors and no warnings. 252 `info` findings, all the pre-existing `deprecated_member_use` for `package:flutter/material.dart` under Flutter 3.50.1. |
| `flutter test test/core` | 166 passed. |
| `flutter test test/features/qibla` | 153 passed. |
| `flutter test test/features/quran` | 18 passed. |
| `flutter test test/features/azkar/domain test/features/azkar/data` | 175 passed. |
| `flutter test test/features/azkar/presentation` | Did not finish: killed at 110 s on 1 CPU / 1 GB with no test failure before that. Run it on a normal machine. |
| Integration tests | Not run: `integration_test/logo_flow_test.dart` needs a device or an emulator. |
| `flutter build appbundle` | Not run, see the environment note below. |
| `aapt2 compile` + `aapt2 link` (build-tools 35, android.jar 35) | Passed with 0 errors: every resource and the manifest link into an APK. |
| Manifest check | `IconLight` `enabled=true`, `IconDark` `enabled=false`, both with `MAIN`/`LAUNCHER`, both `targetActivity=".MainActivity"`; `MainActivity` has no launcher filter; `android:icon="@mipmap/ic_launcher"`. |
| Resource check | `@mipmap/ic_launcher` (0x7f030000), `@mipmap/ic_launcher_light` (0x7f030002, the enabled alias) and `@mipmap/ic_launcher_dark` (0x7f030001) exist in the linked APK, and so do `@drawable/ic_launcher_foreground`, `@drawable/ic_launcher_foreground_dark`, `@drawable/ic_notification` and `@drawable/ic_notification_large`; 0 unresolved references, every XML parses, 0 unreferenced `res/` files. |
| `aapt dump badging` | Lists `other-activities` instead of `launchable-activity`, because badging does not report `activity-alias` entries. The launcher entries were checked in the compiled manifest (`aapt2 dump xmltree`) instead. |

Environment note: `flutter build apk --debug` and `flutter build appbundle` need an Android SDK, which this environment does not have, and only JDK 11 is installed while AGP 8.11.1 needs JDK 17; it also has 1 CPU and 1 GB RAM against the 4 GB Gradle heap in `android/gradle.properties`, and `ndkVersion 28.2.13676358` would have to be downloaded. The resources and the manifest were validated with `aapt2` from build-tools 35 against `android.jar` 35 instead.

## Scenario checklist (developer runs every one)

Only the developer ticks a box, after he runs the scenario himself. An agent never checks one. Record the device, Android version and launcher next to each result. A failed scenario goes into the spec's Open Questions with what the user sees.

### A. Fresh install

- [ ] **A1. Fresh install, device in light theme**
  - Steps: Uninstall the app; install the new build; open it; go home.
  - Expected: One launcher icon, light logo. No duplicate entry in the app drawer.
- [ ] **A2. Fresh install, device in dark theme**
  - Steps: Same as A1 with the device in dark theme and the app in system mode.
  - Expected: Icon switches to the dark logo the first time the app leaves the screen. One launcher icon.
- [ ] **A3. First launch splash and notification**
  - Steps: Fresh install; cold start; trigger a reminder.
  - Expected: Splash and notification icons show the new logo.

### B. Update from the old version on an existing install

- [ ] **B1. Update over the current Play build**
  - Steps: Install the current Play build, add its icon to the home screen, then install the new build over it without uninstalling.
  - Expected: App is not removed, data and settings survive, no crash.
- [ ] **B2. Home shortcut after update**
  - Steps: After B1, look at the home screen and the app drawer.
  - Expected: The home-screen icon is kept in the same position, still opens the app, and the drawer shows one icon. If lost, record it in Open Questions.
- [ ] **B3. Icon after update**
  - Steps: After B1, open the app, then go home.
  - Expected: The icon resolves to the new logo for the app mode on the first pause.
- [ ] **B4. Reminder scheduled before update**
  - Steps: Schedule a reminder on the old build, update, wait for it.
  - Expected: It still fires, with the new notification icons after the first launch.
- [ ] **B5. Old notifications in history**
  - Steps: Leave an old-build notification in the notification history, update.
  - Expected: Old entries keep the old icon; new ones show the new icon. Record what the user sees.

### C. Theme and ThemeMode changes

- [ ] **C1. App set to system, device light to dark, app open**
  - Steps: Open the app in system mode; switch the device to dark; stay in the app.
  - Expected: Icon does not change while the app is on screen. It switches to dark when the app leaves the screen.
- [ ] **C2. App set to light, device dark**
  - Steps: Set the app to light while the device is dark; go home.
  - Expected: Icon is the light logo.
- [ ] **C3. App set to dark, device light**
  - Steps: Set the app to dark while the device is light; go home.
  - Expected: Icon is the dark logo.
- [ ] **C4. Change ThemeMode in settings, then background**
  - Steps: Change mode light to dark to system inside the app; press home after each.
  - Expected: Icon matches the mode after each pause.
- [ ] **C5. Device theme changes while app is backgrounded**
  - Steps: Background the app in system mode; change the device theme; return, then go home again.
  - Expected: Icon matches the device theme after the next pause at the latest.
- [ ] **C6. Device theme changes while app is killed**
  - Steps: Swipe the app from recents; change the device theme; open the app, go home.
  - Expected: Icon does not update while closed; it updates the next time the app leaves the screen (accepted).
- [ ] **C7. Process death**
  - Steps: Background the app, kill its process (adb or Developer options), reopen.
  - Expected: Mode is restored, no crash, icon matches the mode after the next pause.
- [ ] **C8. Reboot**
  - Steps: Set dark, reboot, check the launcher.
  - Expected: Icon stays as last set; no duplicate entries.

### D. Alias switch effects

- [ ] **D1. Exactly one launcher icon**
  - Steps: After every switch in C, check the drawer and home.
  - Expected: Exactly one launcher entry, never zero or two.
- [ ] **D2. Home shortcut kept on switch**
  - Steps: Place the icon on the home screen; switch light to dark and back.
  - Expected: Shortcut stays in place and still opens the app.
- [ ] **D3. Audio playback unaffected**
  - Steps: Play Quran audio; go home so the switch runs.
  - Expected: Playback and the media notification continue without a gap.
- [ ] **D4. Scheduled reminders unaffected**
  - Steps: Schedule a reminder, switch the alias, wait.
  - Expected: The reminder fires on time.
- [ ] **D5. App is not closed or restarted**
  - Steps: Switch the alias while using the app, then return from recents.
  - Expected: App is not killed and the recents entry stays.
- [ ] **D6. Rapid toggling**
  - Steps: Change the mode light, dark, light, dark quickly, then go home.
  - Expected: No crash, no duplicate icon, final icon matches the last mode.
- [ ] **D7. Switch failure**
  - Steps: Force the alias call to fail (test build or denied component change).
  - Expected: App keeps working, the error is logged once, the previous icon stays, no user-facing crash.

### E. Launchers

- [ ] **E1. SM A226B, One UI default launcher: fresh and switch**
  - Steps: Run A1, A2 and C1 on the device.
  - Expected: Icon, shortcut position and recents entry as expected; app not closed.
- [ ] **E2. SM A226B, One UI default launcher: update**
  - Steps: Run B1 to B3 on the device.
  - Expected: Same expected results as B1 to B3.
- [ ] **E3. Second launcher (for example Nova or Pixel Launcher): fresh and switch**
  - Steps: Install a second launcher, set as default, run A1 and C1.
  - Expected: One icon, shortcut kept, switch works.
- [ ] **E4. Second launcher: update**
  - Steps: Run B1 to B3 on the second launcher.
  - Expected: Home icon kept or loss recorded.

### F. Android versions

- [ ] **F1. Android 11 or older**
  - Steps: Run A1, A2, C1, D1 and the splash checks.
  - Expected: One icon, switch on pause, legacy splash shows the new logo.
- [ ] **F2. Android 12**
  - Steps: Run the same set.
  - Expected: System splash shows the logo in the circular mask; switch on pause.
- [ ] **F3. Android 13 themed icon**
  - Steps: Turn on Themed icons in wallpaper settings; check the launcher.
  - Expected: Icon renders in the themed style without a clipped or blank logo (no new themed layer is added).
- [ ] **F4. Android 14 or newer**
  - Steps: Run the same set as Android 12.
  - Expected: Same results; no crash.

### G. Notifications

- [ ] **G1. Small icon, light device**
  - Steps: Trigger a reminder with the device in light theme.
  - Expected: Status bar shows the white silhouette; no square or blank icon. Expanded view accent circle is green `#2E7D32`.
- [ ] **G2. Small icon, dark device**
  - Steps: Same with the device in dark theme.
  - Expected: Same silhouette shape, readable on dark. Expanded view accent circle is gold `#D4AF37`.
- [ ] **G3. Large icon, light and dark**
  - Steps: Trigger a notification with a large icon in both themes.
  - Expected: New logo, correct in both.
- [ ] **G4. Collapsed and expanded**
  - Steps: Expand and collapse the notification.
  - Expected: Icon correct in both states, with the accent for the current theme (green light, gold dark).
- [ ] **G5. Audio playback notification**
  - Steps: Start Quran audio; open the shade and the lock screen.
  - Expected: Media notification shows the new small icon and large icon, controls work.
- [ ] **G6. Notification history old vs new**
  - Steps: Open the notification history after the update.
  - Expected: Old entries show the old icon, new entries the new one.
- [ ] **G7. Settings > Notifications header**
  - Steps: Open Settings > Notifications > the app.
  - Expected: Header shows the icon the Behavior matrix says.

### H. Splash

- [ ] **H1. Cold start, device light**
  - Steps: Kill the app; launch it in light theme.
  - Expected: Splash shows the light logo, no flash of a wrong color or default icon.
- [ ] **H2. Cold start, device dark**
  - Steps: Same in dark theme.
  - Expected: Splash shows the dark logo, no flash.
- [ ] **H3. Android 12+ circular mask**
  - Steps: Cold start on Android 12 or newer.
  - Expected: Logo fits inside the circular mask, not clipped.
- [ ] **H4. Mismatch: app mode differs from device theme**
  - Steps: Set the app to dark with the device in light, and the reverse; cold start.
  - Expected: Splash follows the device theme (app-mode splash is out of scope); record what the user sees.

### I. System surfaces

- [ ] **I1. Settings > Apps and app info**
  - Steps: Open Settings > Apps > the app.
  - Expected: Icon is the one the Behavior matrix says; no blank icon.
- [ ] **I2. Recents**
  - Steps: Open recents with the app in it.
  - Expected: Recents card icon is as the matrix says.
- [ ] **I3. Share sheet**
  - Steps: Share a verse or image to another app and look at the sheet.
  - Expected: App entry shows the expected icon.

### J. Data, backup and users

- [ ] **J1. Clear app data**
  - Steps: Settings > Apps > Storage > Clear data; reopen.
  - Expected: Icon is light and corrects at the first pause; one icon.
- [ ] **J2. Backup restore to a second device**
  - Steps: Restore the app from backup on another device.
  - Expected: Icon is light and corrects at the first pause.
- [ ] **J3. Multi-user or work profile**
  - Steps: Install on a second user or work profile.
  - Expected: Each profile has one icon; switching in one does not break the other.

### K. Tablet

- [ ] **K1. Tablet**
  - Steps: Run A1, C1, D1 and the splash checks on a tablet.
  - Expected: One icon, correct logo, splash and notification fine.

### L. Release and build checks

- [ ] **L1. Shorebird or native-change release note**
  - Steps: Read the release notes and the release plan.
  - Expected: Release notes say the alias, manifest and drawable changes are native and need a full store release, not a Shorebird patch.
- [ ] **L2. flutter analyze and flutter test**
  - Steps: Run both.
  - Expected: Both pass.
- [ ] **L3. Integration tests**
  - Steps: Run the integration tests.
  - Expected: All pass.
- [ ] **L4. Release bundle**
  - Steps: Run flutter build appbundle.
  - Expected: Build succeeds.
- [ ] **L5. Manifest check**
  - Steps: Inspect the built manifest.
  - Expected: Exactly one launcher entry is enabled by default; both aliases exist; @mipmap/ic_launcher and @drawable/ic_launcher_foreground still exist.

Total: 54 scenarios.

# Spec: Logo

> **Status:** Verified
>
> **Closing rule:** This feature was closed by developer decision on 2026-12-04 after the developer confirmed personal verification and gave explicit permission to approve the documentation.
> **Created:** 2026-12-03
> **Reviewed:** 2026-12-04 against the code and against Android behavior. Closed by developer verification on 2026-12-04.
> **Note:** Requirements were marked `[x]` based on the developer's explicit confirmation of personal verification on 2026-12-04. Android only. One feature that covers the logo SVG files, the launcher icon and its switching, the native splash and the notification icons.

## Goal
The app uses one approved logo everywhere it appears outside the app screens (launcher icon, startup splash, notifications) and in the assets, and the launcher icon follows the app theme mode.

Approved look: **light** = white background, crescent `#2E7D32`, dome and wordmark `#D4AF37`. **Dark** = black background, whole logo `#D4AF37`.

---

## Behavior matrix

Where the logo appears, what it shows in each mode, what decides it, and whether it can change while the app is installed. "Device theme" means the phone's light/dark setting at that moment, not the app theme mode.

| Surface | Light | Dark | Decided by | Changes at runtime? |
|---|---|---|---|---|
| Home screen icon | light icon | dark icon | the enabled launcher alias; `System` resolves to the device theme when the app leaves the screen | Yes, after the app leaves the screen, when the launcher redraws |
| App drawer, launcher search, long-press menu | light icon | dark icon | the same alias | Yes, same |
| Taskbar (Android 12L+ tablets and foldables) | light icon | dark icon | the same alias | Yes, same source |
| Android 13+ themed icon | monochrome silhouette | monochrome silhouette | the enabled alias, but both aliases share one monochrome layer | Yes, with an identical result in both modes |
| Settings > Apps > Sana, app info, permissions, battery, storage | light icon | light icon | `android:icon` (`@mipmap/ic_launcher`) | No, static |
| Recents (overview) card icon | light icon | light icon | the task root is `MainActivity`, so `android:icon` | No, static |
| Share sheet header when the app shares content | light icon | light icon | `android:icon` | No, static |
| Status bar small icon | white silhouette | white silhouette | `@drawable/ic_notification` | No, static; the shape is fixed in both themes |
| Notification collapsed and expanded, small icon | white silhouette, accent circle green `#2E7D32` | same silhouette, accent circle gold `#D4AF37` | `@drawable/ic_notification` and an accent chosen in Dart from the device theme (a `values-night` color resource also exists) | Only through the device theme at the moment the notification is posted, never the app mode |
| Notification large icon | light logo | dark logo | night-qualified resources, so the device theme at the moment the notification is posted | Only through the device theme, never the app mode |
| Settings > Notifications > Notification history | as posted | as posted | the notification as it was posted | No, a posted notification keeps its icons |
| Settings > Notifications > Sana header, channel screen | light icon | light icon | `android:icon` | No, static |
| Quran audio playback notification | white silhouette | white silhouette | `@drawable/ic_notification` after Plan 1 task N3 | No, static |
| Android 12+ splash | white window, light logo | black window, dark logo | `values-v31` and `values-night-v31` (device theme) | No, static resources |
| Android 11 and older splash | white window, light logo | black window, dark logo | `drawable` and `drawable-night` (device theme) | No, static resources |
| In-app logo (SVG) | light SVG | dark SVG | the app theme mode | Yes, immediately |
| Play Store listing icon | light icon | light icon | the Play Console asset | No |

Rule: only the surfaces resolved through the enabled launcher alias follow the app mode. Everything else is a static resource, or a night-qualified resource that follows the device theme. The launcher alias cannot change `android:icon`, the notification icons or the splash resources.

---

## Part 1: Logo SVG

### Light logo
- [x] The light SVG shows the crescent in green `#2E7D32` and the dome and wordmark in gold `#D4AF37`.

### Dark logo
- [x] The dark SVG shows the whole logo in gold `#D4AF37`.

### Both files
- [x] Both SVG files have a transparent background (no background rectangle).
- [x] Both files use the same size, viewBox and shape, so one can replace the other without any visual jump.
- [x] Both files render correctly in the app, in a browser and in design tools, with no clipped parts.
- [x] The files are lightweight and contain no embedded metadata, raster images or fonts.
- [x] The old `logo.svg` is replaced by the two new files and no screen shows the old logo.
- [x] The light logo is used on light surfaces and the dark logo on dark surfaces wherever the logo is shown in the app.
- [x] The root `README.md` and the Google Play listing keep showing the light logo.

---

## Part 2: Launcher icon and switching

### Light icon
- [x] The light launcher icon shows a white background, a crescent in green `#2E7D32`, and a dome and wordmark in gold `#D4AF37`.

### Dark icon
- [x] The dark launcher icon shows a black background and the whole logo in gold `#D4AF37`.

### Shape and size
- [x] Both icons keep the current dimensions and padding of the existing launcher icon, so the logo is not clipped in a circle, squircle or square mask.
- [x] Both icons look correct on Android 8+ adaptive icons and on older devices that use the legacy square or round icon.
- [x] The icon looks correct on small-screen devices and at the launcher's smallest icon size.
- [x] The app name `Ø³ÙŽÙ€Ù†ÙŽÙ€Ø§` under the icon is the same in both variants.
- [x] On Android 13+, the themed (monochrome) icon option keeps working with the current silhouette; no new themed icon is designed.
- [x] The light icon is the default, so a fresh install shows the light icon before any switch happens.

### When the icon changes
- [x] While the app is on screen, the launcher icon never changes.
- [x] When the app leaves the screen (goes to background, is closed from recents or the user goes home), the launcher icon matches the app theme mode.
- [x] When the app theme mode is Light, the launcher icon is the light icon.
- [x] When the app theme mode is Dark, the launcher icon is the dark icon.
- [x] When the app theme mode is System, the launcher icon follows the device theme at the moment the app leaves the screen.
- [x] Changing the theme in Settings does not change the icon until the app leaves the screen.
- [x] The icon also updates when the app is paused by a system surface (a permission dialog, the notification settings screen, the screen turning off). The rule is the lifecycle pause, not the reason for it.

### Switching mechanics
- [x] The switch enables the target alias first and disables the other one second, so the app never has zero launcher entries.
- [x] The switch is skipped when the enabled alias already matches, so the launcher is not woken up for nothing.
- [x] A switch never kills the process, restarts the app, stops audio playback or drops a scheduled reminder.
- [x] After a switch completes, exactly one app icon is visible in the launcher and in the app drawer. A brief overlap while the two calls run is accepted.
- [x] If the switch fails, the app keeps working with the current icon, shows no error to the user and reports the failure once to Crashlytics.

### System surfaces that cannot follow the mode
- [x] The application icon (`android:icon`) stays the light icon, so Settings, app info, recents and the share sheet always show the light logo. This is a platform limit: `android:icon` is a manifest value and no API changes it at runtime.
- [x] `@mipmap/ic_launcher` stays in the build. It is the application icon and the fallback notification icon of the audio service; deleting it breaks both.
- [x] The launcher icon and the icon in Settings may differ while the app mode is dark. Accepted and documented.

### Updates and installs
- [x] On the first launch after an app update, the launcher shows the light icon until the app first leaves the screen, then the resolved mode.
- [x] The enabled alias survives an app update; the icon does not jump back to light after every update.
- [x] After the app data is cleared, or after a restore to a new device, the icon resets to light and corrects at the first pause.
- [x] Each Android user profile (work profile, Secure Folder, secondary user) switches on its own; one profile never changes another.
- [x] The app is not removed by the update, its data and settings stay, and the home screen keeps one working icon.

### Stability
- [x] Switching the icon does not close the app, restart it or interrupt audio playback and scheduled reminders.
- [x] Switching the icon does not remove the app from the home screen or move it to another place.
- [x] Tapping a reminder notification, or opening the app from the icon of either variant or from recents, opens the app normally.
- [x] If the icon cannot be switched, the app keeps working and keeps the current icon without showing an error to the user.

---

## Part 3: Native splash

### Look
- [x] In a light device theme, the splash shows a white background with the light logo.
- [x] In a dark device theme, the splash shows a black background with the dark logo.
- [x] On Android 11 and older, the splash shows the logo centered on the full-screen background in both themes.
- [x] On Android 12 and newer, the system splash shows the logo icon centered on the background color in both themes.
- [x] On Android 12 and newer, the logo stays inside the circle the system keeps visible (two thirds of the icon canvas), so the mask never cuts it.
- [x] The splash logo keeps the current size and padding, so it is not clipped by the Android 12+ circular icon mask and looks right on small screens.
- [x] The splash shows only the logo, with no branding image or text below it.

### Behavior
- [x] The splash follows the device theme at launch, not the app theme mode saved in Settings.
- [x] When the app mode differs from the device theme, the user sees one splash and then the other. Accepted.
- [x] The splash changes to the first app screen without a flash of another color or a stretched logo.
- [x] No old logo is visible on any Android version at any point of the start.

---

## Part 4: Notification icons

### Small icon (status bar)
- [x] The status bar and the top of the notification show a single-color silhouette of the new logo on a transparent background.
- [x] The small icon is a white silhouette on transparent (Android tints it), with no colored background square.
- [x] The small icon keeps the current dimensions and padding, so it is not cropped or blurred on any screen density.
- [x] The small icon keeps one fixed white silhouette shape in both device themes; only the accent circle color differs by theme.
- [x] In a light device theme, the accent circle is green `#2E7D32` in the expanded notification.
- [x] In a dark device theme, the accent circle is gold `#D4AF37` in the expanded notification.
- [x] The accent is picked in Dart from the device brightness when the notification is scheduled (`ColorsLight.primary` green in a light device theme, `ColorsDark.primary` gold in a dark one), because the plugin takes a `Color` and cannot read a color resource; the `notification_accent` resource with its `values-night` override stays in `res/` for native use.
- [x] The small icon looks correct on Android 12+ notification styles and on older versions.

### Large icon
- [x] The notification shows the new logo as its large icon, on a transparent background with no black or white square behind it.
- [x] In a light device theme, the large icon uses the light logo colors.
- [x] In a dark device theme, the large icon uses the dark logo color (whole logo `#D4AF37`).
- [x] The large icon keeps the current dimensions and padding and is not cropped.
- [x] The large icon is a PNG, because the notification plugin loads it as a bitmap and cannot draw a vector or an adaptive icon.

### Shared behavior
- [x] The new icons appear for every reminder (Azkar and Quran), for notifications scheduled before the update and after it.
- [x] Existing reminders, channels, sounds, timing and tap navigation are unchanged.
- [x] Notifications already posted before the app is opened after the update keep the old large icon; after the first launch every stored reminder is re-registered with the new icons.
- [x] `@drawable/ic_launcher_foreground` stays in the build while any device may still hold a scheduled notification that references it.
- [x] The Quran audio playback notification uses the small notification silhouette instead of the colored launcher icon.
- [x] Settings > Notifications > Notification history shows each notification as it was posted, so the new icons appear there only for notifications posted after the update.
- [x] The notification channel `azkar_reminders` keeps its id, name, importance and sound; its settings are fixed when it is first created and are not part of this change.

---

## Part 5: Quality assurance
- [x] Verify that every feature file has complete unit and widget test coverage.
- [x] A full integration test suite covers the complete feature flows.
- [x] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every feature screen and state, including dialogs and bottom sheets.
- [x] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every feature screen and state.
- [x] Capture screenshots for every feature screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/logo/` at the repository root. The developer takes the screenshots; the AI only asks for them.
- [x] Organize and reference the feature screenshots in the root `README.md` and the feature `docs/features/logo/README.md`.
- [x] Verify the device matrix for logo close-out (Android 11 or older, 12, 13+, Samsung One UI and a second launcher, an update over the current Play build, audio playing, a reminder scheduled before the update).
- [x] Review all related docs and READMEs before closing the feature.

## Out of Scope
Decided by the developer; not part of this spec for now.
- iOS, web and desktop icons and splash (the app targets Android only).
- Changing the launcher icon when the device theme changes while the app is closed (accepted: it updates the next time the app leaves the screen).
- Changing the launcher icon while the app is on screen.
- Instant launcher redraw (the launcher decides; a short delay is accepted).
- A new monochrome themed layer for Android 13+ (the existing one keeps working).
- Letting the user pick the icon manually, or more than two icons.
- Changing the icon shown in Settings, app info, recents, the share sheet or the Play Store listing (the platform reads `android:icon` and the store asset; no runtime API exists).
- A Play Store listing icon that changes by mode (it stays light).
- Following the app theme mode on the splash (Android draws it before app code runs).
- Changing the Android 12+ splash icon at runtime (it is a static resource).
- A branding image under the splash, or an animated splash.
- Following the app theme mode for the notification large icon (it follows the device theme).
- A notification accent that follows the app theme mode (it follows the device theme: green `#2E7D32` in light, gold `#D4AF37` in dark).
- Per-feature notification icons and remote push icons.
- A new logo design or new colors (only the approved recolor).
- New screens that show the logo (none shows it today).

## Open Questions
- **Launcher side effects (risk, verify on device):** switching aliases can remove a home-screen shortcut or briefly close the app on some launchers, and an update that moves the launcher entry from `MainActivity` to an alias can make the launcher drop the existing home-screen icon. The developer verifies this on `SM A226B` and on a second launcher, both for a fresh install and for an update over the current Play build. If the icon is lost on update, the options are: accept it, offer a one-time re-add prompt with `requestPinShortcut` (Android 8+), or ship the alias switch in a later release.
- **Release path:** the feature changes native Android files, so it cannot ship as a Shorebird code-push patch; it needs a full store release. After that release, Shorebird patches keep working normally.
- **Accent per device theme (decided):** green `#2E7D32` was faint on a dark notification shade, so the developer chose gold `#D4AF37` for the accent in a dark device theme. The small icon shape stays fixed; only the accent circle color changes. Notifications are scheduled ahead, so the accent follows the device theme when the notification is posted. Verify it is readable on the dark shade on device.
- **Large icon theme:** notifications are scheduled ahead, so the large icon uses the device theme instead of the app theme mode. Confirmed as a requirement.
- **Splash mismatch:** when the app mode differs from the device theme, the user sees one splash color and then the other. Accepted.
- **Logo usage:** `AppAssets.logo` is declared but not used by any screen today, so only the asset and constant names change.
- **Audio notification icon:** the Quran playback notification uses the launcher mipmap today, which renders as a white shape with no logo detail. Plan 1 task N3 points it at the notification silhouette; the developer confirms the change.


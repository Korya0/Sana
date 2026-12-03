# Spec: Logo

> **Status:** Draft
> **Created:** 2026-12-03
> **Note:** All requirements start unchecked and are compared against the code later. Goal, Out of Scope and the decisions below were approved by the developer on 2026-12-03. Android only. One feature that covers the logo SVG files, the launcher icon and its switching, the native splash and the notification icons.

## Goal
The app uses one approved logo everywhere it appears outside the app screens (launcher icon, startup splash, notifications) and in the assets, and the launcher icon follows the app theme mode.

Approved look: **light** = white background, crescent `#2E7D32`, dome and wordmark `#D4AF37`. **Dark** = black background, whole logo `#D4AF37`.

---

## Part 1: Logo SVG

### Light logo
- [ ] The light SVG shows the crescent in green `#2E7D32` and the dome and wordmark in gold `#D4AF37`.

### Dark logo
- [ ] The dark SVG shows the whole logo in gold `#D4AF37`.

### Both files
- [ ] Both SVG files have a transparent background (no background rectangle).
- [ ] Both files use the same size, viewBox and shape, so one can replace the other without any visual jump.
- [ ] Both files render correctly in the app, in a browser and in design tools, with no clipped parts.
- [ ] The files are lightweight and contain no embedded metadata, raster images or fonts.
- [ ] The old `logo.svg` is replaced by the two new files and no screen shows the old logo.
- [ ] The light logo is used on light surfaces and the dark logo on dark surfaces wherever the logo is shown in the app.
- [ ] The root `README.md` and the Google Play listing keep showing the light logo.

---

## Part 2: Launcher icon and switching

### Light icon
- [ ] The light launcher icon shows a white background, a crescent in green `#2E7D32`, and a dome and wordmark in gold `#D4AF37`.

### Dark icon
- [ ] The dark launcher icon shows a black background and the whole logo in gold `#D4AF37`.

### Shape and size
- [ ] Both icons keep the current dimensions and padding of the existing launcher icon, so the logo is not clipped in a circle, squircle or square mask.
- [ ] Both icons look correct on Android 8+ adaptive icons and on older devices that use the legacy square or round icon.
- [ ] The icon looks correct on small-screen devices and at the launcher's smallest icon size.
- [ ] The app name `سَـنَـا` under the icon is the same in both variants.
- [ ] On Android 13+, the themed (monochrome) icon option keeps working with the current silhouette; no new themed icon is designed.
- [ ] The light icon is the default, so a fresh install shows the light icon before any switch happens.

### When the icon changes
- [ ] While the app is on screen, the launcher icon never changes.
- [ ] When the app leaves the screen (goes to background, is closed from recents or the user goes home), the launcher icon matches the app theme mode.
- [ ] When the app theme mode is Light, the launcher icon is the light icon.
- [ ] When the app theme mode is Dark, the launcher icon is the dark icon.
- [ ] When the app theme mode is System, the launcher icon follows the device theme at the moment the app leaves the screen.
- [ ] Changing the theme in Settings does not change the icon until the app leaves the screen.

### Stability
- [ ] Switching the icon does not close the app, restart it or interrupt audio playback and scheduled reminders.
- [ ] Switching the icon does not remove the app from the home screen or move it to another place.
- [ ] Tapping a reminder notification, or opening the app from the icon of either variant or from recents, opens the app normally.
- [ ] Only one app icon is ever visible in the launcher and in the app drawer.
- [ ] If the icon cannot be switched, the app keeps working and keeps the current icon without showing an error to the user.

---

## Part 3: Native splash

### Look
- [ ] In a light device theme, the splash shows a white background with the light logo.
- [ ] In a dark device theme, the splash shows a black background with the dark logo.
- [ ] On Android 11 and older, the splash shows the logo centered on the full-screen background in both themes.
- [ ] On Android 12 and newer, the system splash shows the logo icon centered on the background color in both themes.
- [ ] The splash logo keeps the current size and padding, so it is not clipped by the Android 12+ circular icon mask and looks right on small screens.
- [ ] The splash shows only the logo, with no branding image or text below it.

### Behavior
- [ ] The splash follows the device theme at launch, not the app theme mode saved in Settings.
- [ ] The splash changes to the first app screen without a flash of another color or a stretched logo.
- [ ] No old logo is visible on any Android version at any point of the start.

---

## Part 4: Notification icons

### Small icon (status bar)
- [ ] The status bar and the top of the notification show a single-color silhouette of the new logo on a transparent background.
- [ ] The small icon is a white silhouette on transparent (Android tints it), with no colored background square.
- [ ] The small icon keeps the current dimensions and padding, so it is not cropped or blurred on any screen density.
- [ ] The small icon is tinted green `#2E7D32` in the expanded notification in both light and dark mode.
- [ ] The small icon looks correct on Android 12+ notification styles and on older versions.

### Large icon
- [ ] The notification shows the new logo as its large icon, on a transparent background with no black or white square behind it.
- [ ] In a light device theme, the large icon uses the light logo colors.
- [ ] In a dark device theme, the large icon uses the dark logo color (whole logo `#D4AF37`).
- [ ] The large icon keeps the current dimensions and padding and is not cropped.

### Shared behavior
- [ ] The new icons appear for every reminder (Azkar and Quran), for notifications scheduled before the update and after it.
- [ ] Existing reminders, channels, sounds, timing and tap navigation are unchanged.

---

## Part 5: Quality assurance
- [ ] Verify that every feature file has complete unit and widget test coverage.
- [ ] A full integration test suite covers the complete feature flows.
- [ ] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every feature screen and state, including dialogs and bottom sheets.
- [ ] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every feature screen and state.
- [ ] Capture screenshots for every feature screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/logo/` at the repository root. The developer takes the screenshots; the AI only asks for them.
- [ ] Organize and reference the feature screenshots in the root `README.md` and the feature `docs/features/logo/README.md`.
- [ ] Review all related docs and READMEs before closing the feature.

## Out of Scope
Decided by the developer; not part of this spec for now.
- iOS, web and desktop icons and splash (the app targets Android only).
- Changing the launcher icon when the device theme changes while the app is closed (accepted: it updates the next time the app leaves the screen).
- Changing the launcher icon while the app is on screen.
- Instant launcher redraw (the launcher decides; a short delay is accepted).
- A new monochrome themed layer for Android 13+ (the existing one keeps working).
- Letting the user pick the icon manually, or more than two icons.
- A Play Store listing icon that changes by mode (it stays light).
- Following the app theme mode on the splash (Android draws it before app code runs).
- Changing the Android 12+ splash icon at runtime (it is a static resource).
- A branding image under the splash, or an animated splash.
- Following the app theme mode for the notification large icon (it follows the device theme).
- A different notification accent color per mode (it stays green `#2E7D32` in both).
- Per-feature notification icons and remote push icons.
- A new logo design or new colors (only the approved recolor).
- New screens that show the logo (none shows it today).

## Open Questions
- **Launcher side effects (assumption):** Switching icons by enabling one launcher entry and disabling the other can, on some launchers (for example Samsung One UI), remove a home-screen shortcut or briefly close the app. The assumption is that switching only in the background makes this acceptable. The developer verifies it on a real device (`SM A226B`) before closing the feature.
- **Release path (assumption):** The feature changes native Android files, so it cannot ship as a Shorebird code-push patch; it needs a full store release. The assumption is that this is acceptable.
- **Faint accent on a dark shade (known limitation):** Green `#2E7D32` is faint on a dark notification shade. The developer accepted it.
- **Large icon theme (assumption):** Notifications are scheduled ahead, so the large icon uses the device theme instead of the app theme mode. The developer confirms.
- **Splash mismatch (assumption):** When the app mode differs from the device theme, the user sees one splash color and then the other. Assumed acceptable.
- **Logo usage (assumption):** `AppAssets.logo` is declared but not used by any screen today, so only the asset and constant names change.

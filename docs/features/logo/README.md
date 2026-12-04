# Logo

> **Last reviewed:** 2026-12-04
> **Status:** Stable
>
> **Closing rule:** Closed on 2026-12-04 by developer decision after the developer confirmed personal verification and gave explicit permission to approve the feature documentation.

## Purpose & Scope
- **Goal:** One approved logo for the SVG assets, launcher icon, native splash and notification icons; the launcher icon follows the app theme mode and switches only when the app leaves the screen. See `spec.md`.
- **Out of scope:** iOS and web, updating the icon while the app is closed or on screen, a new Android 13 themed layer, manual icon picking, app-mode splash, app-mode notification large icon, an app-mode notification accent (the accent follows the device theme), a new logo design, and changing the icon in Settings, app info, recents, the share sheet or the Play Store listing.

## Sources of Truth
- `assets/svgs/logo_light.svg` and `assets/svgs/logo_dark.svg`
- `android/app/src/main/AndroidManifest.xml` (the application icon and the two launcher aliases)
- `android/app/src/main/res/mipmap-anydpi-v26/` and `mipmap-anydpi-v33/` (adaptive and monochrome layers)
- `android/app/src/main/res/values*/styles.xml` and `drawable*/launch_background.xml` (splash)
- `lib/core/services/app_icon/app_icon_service.dart`
- `lib/core/services/notifications/local_notification_platform.dart`
- `packages/quran_library/lib/src/audio/controller/audio_ctrl.dart` (the audio playback notification icon)
- `pubspec.yaml` (`flutter_launcher_icons`, `flutter_native_splash`)

## Glossary
| Term | Meaning |
|---|---|
| Light / dark logo | Light: crescent `#2E7D32`, dome and wordmark `#D4AF37`, on white. Dark: whole logo `#D4AF37`, on black. SVGs are transparent. |
| Launcher entry | One `activity-alias` per icon variant; exactly one is enabled. |
| Resolved mode | App theme mode turned into light or dark; `System` uses the device theme when the app leaves the screen. |
| Application icon | `android:icon` on `<application>`. Static; Settings, app info, recents and the share sheet read it. |
| Small icon | Status-bar silhouette, white on transparent, tinted by Android. |
| Large icon | Full-color logo on the notification, chosen by the device theme. |
| Notification history | The system screen that lists posted notifications as they were posted. |

## Architecture & Flow
```mermaid
flowchart LR
  SVG[logo_light / logo_dark SVG] --> PNG[Exported PNG resources]
  PNG --> LI[Launcher icons light/dark]
  PNG --> SP[Splash light/dark]
  PNG --> NI[Notification small + large]
  T[ThemeCubit mode] --> S[AppIconService]
  L[App leaves screen] --> B[Lifecycle binding]
  B -->|Resolve System from the device theme| S
  S -->|Result of void, method channel| M[MainActivity: enable one alias, then disable the other]
```

## Where each surface gets its icon
- **Launcher, app drawer, taskbar, long-press menu:** the enabled alias, so they follow the app mode.
- **Settings, app info, recents, share sheet, Play Store:** `android:icon` or the store asset, so they stay light. No API changes them at runtime.
- **Notification small icon, notification history:** `@drawable/ic_notification`, fixed at build time.
- **Notification large icon and splash:** night-qualified resources, so they follow the device theme, not the app mode.
- **Android 13+ themed icon:** the monochrome layer of the enabled alias; both aliases share one layer, so the result is identical in both modes.
- The full surface-by-surface table is the Behavior matrix in `spec.md`.

## Edge Cases & Limitations
- **Launcher delay:** the launcher decides when to redraw; a short delay is accepted. Some launchers keep a cached icon until they restart.
- **Closed app:** a device theme change while the app is closed does not update the icon until the next time the app leaves the screen.
- **Splash:** follows the device theme only; the Android 12+ icon is a static resource and the system shows it inside a circle of two thirds of the icon canvas. `splash_light.png` and `splash_dark.png` keep the logo inside that circle: every opaque pixel is within 65.8% of the half-width against the 66.7% the mask shows, so a regenerated or replaced image must keep that padding.
- **Shared resource:** `ic_notification` is also the Android 13+ monochrome launcher layer; keep its silhouette shape and padding.
- **Large icon resource:** the notification large icon must not reuse the launcher foreground, because the launcher foreground changes with the app mode and the large icon follows the device theme. It must also be a PNG, because the plugin loads it as a bitmap.
- **Audio notification:** `audio_service` defaults its notification icon to `mipmap/ic_launcher`, which is the static light icon. Renaming or deleting `ic_launcher` breaks the Quran playback notification, so it stays in the build and the audio config points at `drawable/ic_notification` instead.
- **Old scheduled notifications:** a notification scheduled before the update stores the drawable name it was created with. `@drawable/ic_launcher_foreground` stays in the build until every device has opened the new version at least once, because `rescheduleAll` runs on startup and re-registers every reminder with the new icons.
- **Posted notifications:** a notification already in the shade or in notification history keeps the icons it was posted with.
- **Update over the current build:** the launcher entry moves from `MainActivity` to an alias, so the launcher may drop the existing home-screen shortcut. Component enabled state survives an update, but not clearing app data or a restore to a new device.
- **Accent per device theme:** green `#2E7D32` in a light device theme, gold `#D4AF37` in a dark one. `flutter_local_notifications` takes a `Color` value, not a resource, so `LocalNotificationPlatform` picks `ColorsLight.primary` or `ColorsDark.primary` from the device brightness when the reminder is scheduled (see D-009). The `notification_accent` color resource with its `values-night` override is also in `res/` for native use. The small icon shape stays one fixed white silhouette.
- **Accent timing:** the accent is fixed when a reminder is scheduled; a device theme change while the app is closed shows the new accent only after the next `rescheduleAll` (app start).
- **Shorebird:** native changes need a full store release, not a code-push patch. Patches work again after that release.
- **Generated files:** files under `res/` come from `flutter_launcher_icons` and `flutter_native_splash`; change the source images and the config, then regenerate.
  - Launcher icons: `dart run flutter_launcher_icons -f flutter_launcher_icons_dark.yaml`, then the same with `flutter_launcher_icons_light.yaml` (dark first, light last).
  - The tool writes one shared `ic_launcher_background` color and one shared `ic_launcher_foreground` drawable per run, and it writes a `<monochrome>` layer into the `mipmap-anydpi-v26` files. After both runs: patch the two `mipmap-anydpi-v26/ic_launcher_{light,dark}.xml` files to `@color/ic_launcher_background_light` / `@color/ic_launcher_background_dark` and to `@drawable/ic_launcher_foreground` / `@drawable/ic_launcher_foreground_dark`, delete the `<monochrome>` layer from them, and keep the two `mipmap-anydpi-v33/ic_launcher_{light,dark}.xml` files with the shared `@drawable/ic_notification` layer.
  - The light run is last on purpose: it leaves `ic_launcher_background` and `ic_launcher_foreground` on the light values, which is what the static `ic_launcher` uses.
  - The tool also writes unreferenced leftovers: `drawable-*/ic_launcher_monochrome.png` and, from older versions, `mipmap-*/ic_launcher_background.png` and `mipmap-*/ic_launcher_foreground.png`. Nothing reads them (the background is a color, the monochrome layer is `ic_notification`), so delete them after a run.
  - Splash: `dart run flutter_native_splash:create`. It also rewrites `AndroidManifest.xml` (it reformats it and drops `android:screenOrientation`), so check that file after a run and revert it when it changed.
- **No deep links, shortcuts or widgets today:** the manifest has no `VIEW` filter outside `<queries>`, and `res/xml/` does not exist. If any is added later, it must be declared on both aliases or on `MainActivity`.

- **Source assets:** `assets/native/` holds master PNGs only and never ships in the app (`pubspec.yaml` bundles `assets/json/azkar/` and `assets/svgs/`). `app_icon.png` is still the source of the static `ic_launcher` and of the iOS and web icons; `app_icon_{light,dark}.png`, `icon_foreground_{light,dark}.png` and `notification_small.png` feed the two launcher configs; `splash_{light,dark}.png` feed the splash config; `notification_large_{light,dark}.png` are the masters the notification large drawables were exported from.

## Decisions
### D-001: Switch icons with launcher aliases
- **Decision:** Two `activity-alias` entries (light, dark) point to `MainActivity`; the app enables one and disables the other.
- **Reason:** Android has no runtime API to change the image of one launcher entry. [Inferred]
- **Rejected alternatives:** Pinned shortcuts, one static icon.
- **Date:** 2026-12-03
- **Status:** Active

### D-002: Switch only when the app leaves the screen
- **Decision:** The switch runs on pause, hide or detach.
- **Reason:** Switching in the foreground can restart or close the app on some launchers. [Inferred]
- **Rejected alternatives:** Switch immediately on theme change.
- **Date:** 2026-12-03
- **Status:** Active

### D-003: Splash follows the device theme
- **Decision:** Light and dark splash follow the system theme at launch.
- **Reason:** Android draws the splash before app code runs. [Confirmed]
- **Rejected alternatives:** App-mode splash.
- **Date:** 2026-12-03
- **Status:** Active

### D-004: Notification accent green in light, gold in dark device theme
- **Decision:** The accent is `#2E7D32` in a light device theme and `#D4AF37` in a dark one. The small icon keeps one fixed white silhouette; only the accent circle color differs. The large icon stays the light or dark logo by device theme.
- **Reason:** The developer chose it. [Confirmed]
- **Rejected alternatives:** Green in both themes (faint on a dark shade), black accent in dark.
- **Date:** 2026-12-04
- **Status:** Active

### D-005: Keep `@mipmap/ic_launcher` as the static application icon
- **Decision:** `android:icon` keeps pointing at `@mipmap/ic_launcher`, which holds the light icon. The aliases get their own `ic_launcher_light` and `ic_launcher_dark` resources.
- **Reason:** `android:icon` cannot change at runtime, Settings and recents read it, and `audio_service` falls back to `mipmap/ic_launcher` for the playback notification. [Confirmed]
- **Rejected alternatives:** Pointing `android:icon` at the light alias icon and deleting `ic_launcher` (breaks the audio notification and leaves Settings with no stable icon).
- **Date:** 2026-12-04
- **Status:** Active

### D-006: Notification and splash icons follow the device theme
- **Decision:** The large icon and the splash use night-qualified resources, so they follow the device theme and never the app mode.
- **Reason:** Reminders are scheduled ahead of time and the splash is drawn before app code runs. [Confirmed]
- **Rejected alternatives:** Building the large icon at post time from the app mode (only helps notifications posted while the app runs).
- **Date:** 2026-12-04
- **Status:** Active

### D-007: Enable the target alias before disabling the other
- **Decision:** The native handler enables the target alias, then disables the current one, both with `DONT_KILL_APP`.
- **Reason:** Disabling first leaves the app with no launcher entry for a moment, which some launchers treat as an uninstall. [Inferred]
- **Rejected alternatives:** Disable first (cleaner single icon, higher risk of losing the shortcut).
- **Date:** 2026-12-04
- **Status:** Active

### D-008: Split the assets plan from the close-out plan
- **Decision:** Plan 4 holds only the SVG and PNG exports (A1-A3) and runs first. Screenshots, verification and the feature lock become Plan 5 and run last.
- **Reason:** Every other plan depends on the exported assets, while the close-out depends on all of them. One commit per plan is kept. [Confirmed]
- **Rejected alternatives:** One plan with two commits (breaks the one-commit-per-plan rule).
- **Date:** 2026-12-04
- **Status:** Active

### D-009: Pick the notification accent in Dart from the device theme
- **Decision:** `LocalNotificationPlatform` sets `color` from the device brightness at schedule time (`ColorsLight.primary` green, `ColorsDark.primary` gold). The `notification_accent` color resource (`values`, `values-night`) exists but the plugin cannot read it.
- **Reason:** `AndroidNotificationDetails.color` accepts a `Color` only. [Confirmed]
- **Rejected alternatives:** A native color resource only (not reachable from the plugin), patching the plugin.
- **Date:** 2026-12-04
- **Status:** Active

### D-010: One foreground drawable per launcher variant
- **Decision:** `ic_launcher_light` uses `@drawable/ic_launcher_foreground` and `ic_launcher_dark` uses `@drawable/ic_launcher_foreground_dark`, a per-density copy of the dark foreground the generator produced.
- **Reason:** `flutter_launcher_icons` writes one shared `ic_launcher_foreground` per run, so without the copy both aliases would show the variant of the last run. [Inferred]
- **Rejected alternatives:** Two Gradle flavors (the project has none), hand-writing every density (loses the generator resizing).
- **Date:** 2026-12-04
- **Status:** Active

## Implementation Status
The implementation plan files that were under `plans/` were executed and removed by developer decision on 2026-12-04. The code and native resources for logo SVGs, notification icons, native splash, and launcher icon switching are present in the repository. On 2026-12-04 the developer confirmed personal verification and gave explicit permission to approve the feature documentation; spec requirements were marked verified accordingly.

## Screenshots

Full gallery: [`screenshots/logo/`](../../../screenshots/logo/). Each frame is named after the surface and suffixed `_light` or `_dark`.

### App icon

<table>
  <tr>
    <td align="center"><b>App icon — light</b><br><img src="../../../screenshots/logo/app_icon_light.png" width="220"></td>
    <td align="center"><b>App icon — dark</b><br><img src="../../../screenshots/logo/app_icon_dark.png" width="220"></td>
  </tr>
</table>

### Splash

<table>
  <tr>
    <td align="center"><b>Splash — light</b><br><img src="../../../screenshots/logo/splash_light.png" width="220"></td>
    <td align="center"><b>Splash — dark</b><br><img src="../../../screenshots/logo/splash_dark.png" width="220"></td>
  </tr>
</table>

### Notification

<table>
  <tr>
    <td align="center"><b>Notification — light</b><br><img src="../../../screenshots/logo/notification_light.png" width="220"></td>
    <td align="center"><b>Notification — dark</b><br><img src="../../../screenshots/logo/notification_dark.png" width="220"></td>
  </tr>
</table>

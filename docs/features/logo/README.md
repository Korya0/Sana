# Logo

> **Last reviewed:** 2026-12-03
> **Status:** In development

## Purpose & Scope
- **Goal:** One approved logo for the SVG assets, launcher icon, native splash and notification icons; the launcher icon follows the app theme mode and switches only when the app leaves the screen. See `spec.md`.
- **Out of scope:** iOS and web, updating the icon while the app is closed or on screen, a new Android 13 themed layer, manual icon picking, app-mode splash, app-mode notification large icon, accent color per mode, a new logo design.

## Sources of Truth
- `assets/svgs/logo_light.svg` and `assets/svgs/logo_dark.svg`
- `android/app/src/main/AndroidManifest.xml`
- `lib/core/services/app_icon/app_icon_service.dart`
- `lib/core/services/notifications/local_notification_platform.dart`
- `pubspec.yaml` (`flutter_launcher_icons`, `flutter_native_splash`)

## Glossary
| Term | Meaning |
|---|---|
| Light / dark logo | Light: crescent `#2E7D32`, dome and wordmark `#D4AF37`, on white. Dark: whole logo `#D4AF37`, on black. SVGs are transparent. |
| Launcher entry | One `activity-alias` per icon variant; exactly one is enabled. |
| Resolved mode | App theme mode turned into light or dark; `System` uses the device theme when the app leaves the screen. |
| Small icon | Status-bar silhouette, white on transparent, tinted by Android. |
| Large icon | Full-color logo on the notification, chosen by the device theme. |

## Architecture & Flow
```mermaid
flowchart LR
  SVG[logo_light / logo_dark SVG] --> PNG[Exported PNG resources]
  PNG --> LI[Launcher icons light/dark]
  PNG --> SP[Splash light/dark]
  PNG --> NI[Notification small + large]
  L[App leaves screen] --> S[AppIconService]
  T[ThemeCubit mode] --> S
  S -->|Result of void, method channel| M[MainActivity: enable one alias]
```

## Edge Cases & Limitations
- **Launcher delay:** The launcher decides when to redraw; a short delay is accepted.
- **Closed app:** A device theme change while the app is closed does not update the icon until the next time the app leaves the screen.
- **Splash:** Follows the device theme only; the Android 12+ icon is a static resource.
- **Shared resource:** `ic_notification` is also the Android 13+ monochrome launcher layer; keep its silhouette shape and padding.
- **Large icon resource:** The notification large icon must not reuse the launcher foreground, because the launcher foreground changes with the app mode and the large icon follows the device theme.
- **Faint accent:** Green `#2E7D32` is faint on a dark notification shade. Known limitation.
- **Shorebird:** Native changes need a full store release, not a code-push patch.
- **Generated files:** Files under `res/` come from `flutter_launcher_icons` and `flutter_native_splash`; change the source images and config, then regenerate.

## Decisions
### D-001: Switch icons with launcher aliases
- **Decision:** Two `activity-alias` entries (light, dark) point to `MainActivity`; the app enables one and disables the other.
- **Reason:** Android has no runtime API to change the image of one launcher entry. [Inferred]
- **Rejected alternatives:** Pinned shortcuts, one static icon.
- **Date:** 2026-12-03
- **Status:** Unconfirmed

### D-002: Switch only when the app leaves the screen
- **Decision:** The switch runs on background or close.
- **Reason:** Switching in the foreground can restart or close the app on some launchers. [Inferred]
- **Rejected alternatives:** Switch immediately on theme change.
- **Date:** 2026-12-03
- **Status:** Unconfirmed

### D-003: Splash follows the device theme
- **Decision:** Light and dark splash follow the system theme at launch.
- **Reason:** Android draws the splash before app code runs. [Confirmed]
- **Rejected alternatives:** App-mode splash.
- **Date:** 2026-12-03
- **Status:** Active

### D-004: Keep the green notification accent in both modes
- **Decision:** The accent stays `#2E7D32`.
- **Reason:** The developer chose it. [Confirmed]
- **Rejected alternatives:** Gold accent in dark mode.
- **Date:** 2026-12-03
- **Status:** Active

## Implementation Plans
Task plans, one per sub-feature, kept in `plans/` (the rules file has no plans file, so they are linked here):
- [01 Notification icons](plans/01_notification_icons.md)
- [02 Native splash](plans/02_native_splash.md)
- [03 Launcher icon](plans/03_launcher_icon.md)
- [04 SVG assets and docs](plans/04_svg_assets_docs.md)

## Screenshots
Taken by the developer under `screenshots/logo/` after implementation: launcher light and dark, splash light and dark (Android 12+ and older), notification light and dark, SVG logos.

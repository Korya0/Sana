# platform violations

- Owner: `tests-docs-config`
- Scope: `android/` (manifest, build config, gradle) and `web/`
- Size: 6 Kotlin files (717 lines), 3 manifests, 2 gradle files, 3 web files, 2 launcher-icon configs
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

## Summary

| Severity | Count |
|---|---|
| blocker | 1 |
| major | 6 |
| minor | 4 |
| nit | 4 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| PLT-001 | `android/app/build.gradle.kts:8` | `DATA-FIREBASE` | blocker | The Google Services Gradle plugin is applied and `settings.gradle.kts:16` declares it, but no `google-services.json` exists anywhere in the repository (and `.gitignore:59` ignores it), so the plugin fails the Android build on any clean clone; nothing in the root README or the build docs tells a new checkout to supply the file | Remove the plugin until Firebase is used, or document the required file and keep a template |
| PLT-002 | `android/app/build.gradle.kts:54` | `GIT-ENHANCE`, `GIT-COMMIT` | major | The release build type signs with the debug keystore (`signingConfig = signingConfigs.getByName("debug")`), so a release APK/AAB cannot be published and any local "release" build is signed with a shared, publicly known key | Add a release signing config fed from `key.properties`, and keep the debug fallback out of the release block |
| PLT-003 | `android/app/build.gradle.kts:56` | `PERF-15` | major | `isMinifyEnabled = false` and `isShrinkResources = false` in the release block, so the shipped binary keeps unused code and resources; `performance.md:21` lists app size as a review item | Enable R8 and resource shrinking for release and keep the proguard rules in the repo |
| PLT-004 | `android/app/build.gradle.kts:58` | `DATA-PLATFORM` | minor | The release block points at `proguard-rules.pro`, but no such file exists in `android/app/`, so the reference is dangling and enabling shrinking later would fail or silently keep nothing | Add the rules file, or drop the line |
| PLT-005 | `android/app/src/main/AndroidManifest.xml:39` | `CR-SENS` | major | `android:showWhenLocked="true"` and `android:turnScreenOn="true"` are set on `MainActivity`, so every screen of the app can draw over the lock screen and wake the device; nothing in the docs or the feature code justifies it, and the Qibla or reminder screens would expose content on a locked device | Remove both attributes, or scope them to a single lock-screen-relevant activity with a documented reason |
| PLT-006 | `web/index.html:132` | `DOC-TRUTH` | major | The web splash image is `assets/assets/svgs/logo.svg`, but the bundled SVGs are `logo_light.svg` and `logo_dark.svg`, so the splash logo is a broken image on the web build | Point at one of the shipped SVGs, or add the missing `logo.svg` |
| PLT-007 | `web/manifest.json:13` | `DOC-TRUTH` | major | The manifest lists `icons/Icon-192.png` and `icons/Icon-512.png`; `web/icons/` holds lowercase `icon-192.png` and `icon-512.png`, so those two 404 on case-sensitive hosting and installability suffers. The two maskable entries (`Icon-maskable-192.png`, `Icon-maskable-512.png`) do resolve, so the fix is two names, not four | Point the two entries at the lowercase files |
| PLT-008 | `web/manifest.json:7` | `UI-5` | nit | The manifest sets `background_color` and `theme_color` to `#ffffff` while `index.html` paints the body and the splash black (`#000000`) and declares `theme-color` black, so the install/launch surface flashes white before the dark splash | Align the manifest colours with the splash, or split them per colour scheme |
| PLT-009 | `web/icons/apple-touch-icon.png:1`, `web/favicon.ico:1` | `PERF-15` | nit | Both files are shipped and never referenced: `index.html` uses `favicon.png` for the icon and `icons/icon-192.png` for the Apple touch icon | Point the tags at the files that exist, or delete the unused pair |
| PLT-010 | `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java:1` | `STYLE-GEN` | minor | A generated file is committed although `android/.gitignore:7` lists it, so a plugin change can leave the tracked copy stale against the real registrant | Untrack it and let the Flutter tool regenerate it |
| PLT-011 | `android/gradle.properties:3` | `PERF-15` | nit | `android.enableJetifier=true` is a migration shim for pre-AndroidX libraries (every dependency here is AndroidX), and `kotlin.incremental=false` turns off incremental Kotlin compilation, slowing every build | Drop both flags and re-test the build |
| PLT-012 | `android/app/src/main/kotlin/com/sana/muslim/app/SalawatRepeatScheduler.kt:446` | `PROJ-DATA` | major | `private const val DEFAULT_SOUND = "salawat_nabi_1"` while the app default is `SalawatRepeatSound.defaultSound = salawatNabi4` (`lib/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart:25`). Any reminder payload that omits the key (`:75`, `:160`, `:423`) plays a different recitation from the one the screen shows | Fall back to `salawat_nabi_4`, or always send the sound in the payload |
| PLT-013 | `android/app/src/main/kotlin/com/sana/muslim/app/MainActivity.kt:18-47` | `DATA-PLATFORM` | nit | Three `MethodChannel`s registered inline, while two of them already have their own class (`AppIconChannel.kt:11`, `SalawatRepeatChannel.kt`) and the volume channel does not | Give the volume channel its own class for one shape across the three |
| PLT-014 | `flutter_launcher_icons_dark.yaml:1`, `flutter_launcher_icons_light.yaml:1` | `DOC-README` | minor | The two configs are the only way to regenerate the launcher icons and no document names them (`project.md:35` sends builds to the Build and Release skill, which does not mention them) | Document both commands next to the build commands |
| PLT-015 | `flutter_launcher_icons_dark.yaml:2-9`, `flutter_launcher_icons_light.yaml:2-9` | `DOC-LAYOUT` | minor | Neither config has a `web:` block, so `web/` icons are never generated with the launcher icon and drift from it (they are already mismatched, PLT-007) | Add a `web:` block per config, or document that web icons are manual |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `android/app/src/main/kotlin/**` (6 files) | `STYLE-LOG` | No `Log.` call in any Kotlin file |
| `android/app/src/main/kotlin/**` | `DATA-PLATFORM` | Channel names follow `sana/<feature_snake>`: `sana/volume_buttons`, `sana/salawat_repeat`, `sana/app_icon` |
| `android/app/src/main/res/mipmap-anydpi-v26`, `-v33` | `PROJ-ID` | Adaptive icons exist for all three identities (`ic_launcher`, `_light`, `_dark`), so the theme-switching aliases are complete |
| `MainActivity.kt:50-65` | `DATA-PLATFORM` | Volume-key interception returns `true` for both keys only while enabled, which is the service's purpose; its missing service doc is `docs/backlog.md` work (PB-011) |
| `android/app/src/main/AndroidManifest.xml:35` | `PROJ-OVR-5` | `android:screenOrientation="portrait"` implements the portrait-lock override; it is the code following the project decision, not a defect |
| `android/app/src/main/AndroidManifest.xml:6` | `DATA-HTTP` | The `INTERNET` permission is justified: Quran ayah audio streams from the network, so removing it would break playback even though the app has no HTTP layer of its own |
| `android/app/src/main/AndroidManifest.xml:9-22` | `DATA-PERM` | The permission set matches the features that need it: `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` for reminders, `SCHEDULE_EXACT_ALARM` for exact alarms, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` for the exemption flow, and the two location permissions for Qibla |
| `android/app/src/main/AndroidManifest.xml:75` | `DATA-PERM` | Both `flutter_local_notifications` receivers are declared with the boot, package-replaced and quick-boot actions, which is what the restore-after-reboot behaviour needs |
| `android/app/src/main/AndroidManifest.xml:102` | `DATA-DEEPLINK` | There is no deep-link `VIEW` filter on any activity, so the router has nothing unvalidated to parse; the `<queries>` block only declares text and browser intents |
| `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_light.xml:1` | `DOC-PRINC` | The adaptive-icon files match the logo README: the two v26 files carry the per-variant background and foreground and no monochrome layer, and the v33 pair adds the shared `ic_notification` monochrome layer |
| `android/app/src/main/res/raw/` | `PROJ-DEC` | The four salawat mp3s are the feature's own bundled sounds, which the notifications D-008 decision allows; they are not a hidden dependency |
| `web/index.html:74` | `UI-*` | The splash markup and its inline styles are web-only and outside the Flutter widget rules; the dark background matches the app's dark theme |
| `android/app/src/main/res/values/styles.xml:1` | `UI-5` | Light and night styles, colours and launch backgrounds all exist as separate resources, so the native splash follows the device theme as the logo README states |

## Notes for the next auditor

- PLT-001 and PLT-002 together mean the Android release path cannot be built or published from a clean checkout; the iOS side is absent by design (`project.md:10`).
- PLT-005 is the only manifest entry with a privacy cost rather than a build cost; it is worth confirming with the developer whether a reminder screen is meant to show over the lock screen.
- The web target is shipped per `project.md:10`, so PLT-006 and PLT-007 are user-visible defects on that platform, not cosmetic ones.

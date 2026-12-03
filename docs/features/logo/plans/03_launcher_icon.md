# Plan 3: Launcher icon and theme-mode switching

Serves spec Part 2. Light and dark launcher icons, switched when the app leaves the screen according to ThemeMode (default System).

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 first, then Plans 1, 2 and 3 (independent of each other), then Plan 5 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Needs Plan 4 task A3 (`app_icon_*.png`, `icon_foreground_*.png`).
- Shares `ic_notification` with Plan 1 (monochrome layer in `mipmap-anydpi-v33`): keep it referenced in both new v33 files.

## Known conflicts
- `res/values/colors.xml` has `ic_launcher_background` `#000000` while `pubspec.yaml` `flutter_launcher_icons` uses `#ffffff`. Resolution: keep `ic_launcher_background` for the static application icon, and add `ic_launcher_background_light` `#FFFFFF` and `ic_launcher_background_dark` `#000000` for the two aliases.
- `flutter_launcher_icons` writes one `ic_launcher_background` color per run, so the second run overwrites the first. The two adaptive XMLs are patched to the per-variant colors after both runs.
- `MainActivity` owns the LAUNCHER filter today; it moves to two `activity-alias` entries, and `android:icon` stays on `<application>`.
- `@mipmap/ic_launcher` must not be deleted. It is the application icon (Settings, app info, recents, share sheet) and the `audio_service` fallback for the playback notification.
- Native changes cannot ship through Shorebird; a full store release is needed.

## Tasks

### L1: Launcher icon resources (light and dark)
- **Serves:** Part 2.
- **Files:** `flutter_launcher_icons_light.yaml`, `flutter_launcher_icons_dark.yaml` (new; the names use underscores because `flutter_launcher_icons-<name>.yaml` is read by the tool as a Gradle flavor), `pubspec.yaml` (keep the current block for the static `ic_launcher`, iOS and web), generated `res/mipmap-*/ic_launcher_{light,dark}*.png`, `res/mipmap-anydpi-v26/ic_launcher_{light,dark}.xml`, `res/mipmap-anydpi-v33/ic_launcher_{light,dark}.xml`, `res/values/colors.xml`.
- **Work:** One config per variant: `android: "ic_launcher_light"` / `"ic_launcher_dark"`, `image_path` from `assets/native/app_icon_{light,dark}.png`, `adaptive_icon_background` `#FFFFFF` / `#000000`, `adaptive_icon_foreground` from `assets/native/icon_foreground_{light,dark}.png`, `adaptive_icon_foreground_inset: 16`, `adaptive_icon_monochrome: assets/native/notification_small.png`, `min_sdk_android: 21`. Run both generators, then patch the two `mipmap-anydpi-v26` and the two `mipmap-anydpi-v33` files to `@color/ic_launcher_background_light` and `@color/ic_launcher_background_dark`. Keep every `ic_launcher*` file that exists today.
- **Verify:** Adaptive icon preview with circle, squircle and square masks for both variants; `flutter build apk --debug`; both v33 files still carry a `monochrome` layer with the `ic_notification` silhouette.

### L2: Two launcher entries in the manifest
- **Serves:** Part 2.
- **Files:** `android/app/src/main/AndroidManifest.xml`.
- **Work:** Keep `android:icon="@mipmap/ic_launcher"` on `<application>`. Remove the MAIN/LAUNCHER filter from `MainActivity` and keep the activity, its attributes and its meta-data. Add `activity-alias` `.IconLight` (`android:enabled="true"`, `android:exported="true"`, `android:icon="@mipmap/ic_launcher_light"`, the same `android:label`, `android:targetActivity=".MainActivity"`, MAIN/LAUNCHER filter) and `.IconDark` (`android:enabled="false"`, `android:icon="@mipmap/ic_launcher_dark"`, same label, same target, same filter), both declared after `MainActivity`.
- **Verify:** Fresh install shows exactly one light icon; the app opens from it; a notification tap opens the app; `aapt dump badging` lists one launcher activity.

### L3: Native switch handler
- **Serves:** Part 2.
- **Files:** `android/app/src/main/kotlin/com/sana/muslim/app/MainActivity.kt` (or a new `AppIconChannel.kt`).
- **Work:** Method channel with one method taking `light` or `dark`. Read `getComponentEnabledSetting` for both aliases first; when the target is already enabled and the other is disabled, return success without touching the package manager. Otherwise enable the target alias with `COMPONENT_ENABLED_STATE_ENABLED or DONT_KILL_APP`, then disable the other with `COMPONENT_ENABLED_STATE_DISABLED or DONT_KILL_APP`. Map `SecurityException` and `IllegalArgumentException` to an error code. Register the channel in `configureFlutterEngine` and clear it in `onDestroy`, like the volume channel.
- **Verify:** Temporary debug call on a device: exactly one icon after the switch, the process id does not change, and a second call with the same variant does nothing.

### L4: Dart icon service
- **Serves:** Part 2.
- **Files:** `lib/core/services/app_icon/app_icon_constants.dart`, `app_icon_platform.dart`, `method_channel_app_icon_platform.dart`, `app_icon_service.dart`, `default_app_icon_service.dart`, DI in `lib/core/di/` wired from `app_initializer.dart`, tests in `test/core/services/app_icon/`.
- **Work:** `AppIconVariant { light, dark }`; `Future<Result<void>> apply(AppIconVariant)`; channel, method and alias names in constants; platform errors mapped to a failure type.
- **Verify:** Unit tests for success and failure with a fake platform.

### L5: Sync with ThemeMode when the app leaves the screen
- **Serves:** Part 2.
- **Files:** a lifecycle binding under `lib/core/widgets/` (a `WidgetsBindingObserver`, like `volume_counter_binding.dart`), `lib/sana_app.dart` (mount it), tests.
- **Work:** On `paused`, `hidden` or `detached`, resolve `ThemeCubit.currentMode` (`System` uses `WidgetsBinding.instance.platformDispatcher.platformBrightness`) and call `AppIconService.apply`. Do nothing on resume or on a foreground theme change. Skip while a switch is already running, so a second pause does not race the first. Failures are silent for the user and reported once to Crashlytics.
- **Verify:** Widget tests per mode and lifecycle state; a pause caused by a system dialog or the screen turning off also switches.

### L6: Integration test and device check
- **Serves:** Part 2.
- **Files:** `integration_test/logo_flow_test.dart`.
- **Work:** Flow test: change theme mode, background the app, assert the service call per mode. Manual pass on `SM A226B` for launcher side effects: one icon after the switch, the home-screen shortcut kept, the app not closed, audio playback and a scheduled reminder unaffected, and a second launcher for comparison.
- **Verify:** `flutter test integration_test/logo_flow_test.dart`, `flutter test`, `flutter analyze` clean; developer confirms Part 2.

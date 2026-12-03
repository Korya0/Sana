# Plan 4: SVG logo, native asset exports and docs closure

Serves spec Part 1 and Part 5 (and supplies the assets for Parts 2, 3, 4). **This plan goes first:** the other three plans depend on tasks A1-A3.

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 (tasks A1-A3) first, then Plans 1, 2 and 3 (independent of each other), then Plan 4 task A4 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- None for A1-A3. A4 depends on Plans 1, 2 and 3 being done.

## Tasks

### A1: Add the feature docs (docs only)
- **Serves:** all Parts (docs).
- **Files:** `docs/features/logo/spec.md`, `docs/features/logo/README.md`, `docs/features/README.md` (add the Logo line).
- **Verify:** Links in the index work; README status `In development`; spec matches the template.

### A2: Logo SVG files
- **Serves:** Part 1.
- **Files:** `assets/svgs/logo_light.svg`, `assets/svgs/logo_dark.svg` (add), `assets/svgs/logo.svg` (delete), `lib/core/constants/app_assets.dart` (`logoLight`, `logoDark` replace `logo`).
- **Work:** Recolor the current logo with the approved colors (light: crescent `#2E7D32`, dome and wordmark `#D4AF37`; dark: whole logo `#D4AF37`), transparent, same viewBox, no embedded metadata.
- **Verify:** Open both in a browser and in the app on light and dark surfaces; `flutter analyze`.

### A3: Source PNG exports for native assets
- **Serves:** Parts 2, 3, 4.
- **Files:** `assets/native/` new files: `app_icon_light.png`, `app_icon_dark.png`, `icon_foreground_light.png`, `icon_foreground_dark.png`, `splash_light.png`, `splash_dark.png`, `notification_small.png` (white silhouette), `notification_large_light.png`, `notification_large_dark.png`.
- **Work:** Export from the A2 SVGs with the same canvas sizes and padding as the current files (icon 1024, splash 1152, foreground 432 and notification small 96 at xxxhdpi, 16% launcher inset kept).
- **Verify:** Compare canvas size and padding against the old files; view each on transparent and colored backgrounds.

### A4: Close-out (after Plans 1-3)
- **Serves:** Part 5, all Parts.
- **Files:** `docs/features/logo/spec.md`, `docs/features/logo/README.md`, root `README.md`, `screenshots/logo/`.
- **Work:** Ask the developer for each screenshot (launcher light/dark, splash light/dark on Android 12+ and older, notification light/dark, SVGs), replace old ones, reference them in both READMEs, update `Last reviewed`, check requirements only after the developer's verification, run `flutter analyze` and the full test suite.
- **Verify:** Every requirement maps to a verified check; docs match the code.

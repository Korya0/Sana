# config violations

- Owner: `tests-docs-config`
- Scope: `analysis_options.yaml`, `pubspec.yaml`, `firebase.json`, `shorebird.yaml`, `.gitignore`, `.gitattributes`, root `README.md`
- Size: 7 files, 390 lines
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

Second pass (2026-12-11): an independent reviewer's delta was verified against the code and applied. Added `CFG-016`; corrected the fix in `CFG-001` and the version-code clause in `CFG-003`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 4 |
| minor | 4 |
| nit | 4 |
| doc | 4 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| CFG-001 | `analysis_options.yaml:6` | `STYLE-TOOL` | major | The analyzer block has no `language:` section, so `strict-casts`, `strict-inference` and `strict-raw-types` are all off, and four required lints are missing: `always_declare_return_types`, `avoid_dynamic_calls`, `directives_ordering` and `unawaited_futures`; `flutter analyze` therefore cannot see the class of defects the standard exists to catch | Add the three strict flags, and the four lints as a `linter: rules:` map (`always_declare_return_types: true`, and so on). Do not copy `code-style.md:8-27` verbatim: it writes the rules as a YAML sequence, which the analyzer rejects (`PB-014`) |
| CFG-002 | repository root | `GIT-ENFORCE` | major | There is no CI configuration and no git hook: no `.github/`, no `.githooks/`, no `lefthook`/`husky` config, so format, analyze and test are enforced only by the agent reading `AGENTS.md` | Add a workflow that runs `dart format --set-exit-if-changed`, `flutter analyze` and `flutter test`, plus a pre-commit hook that runs the same three |
| CFG-003 | `android/local.properties:1` | `GIT-COMMIT` | major | `android/local.properties` is tracked in git even though `android/.gitignore:6` lists it; it pins one developer's machine (`sdk.dir=D:\\Android\\Sdk`, `flutter.sdk=D:\\dev\\flutter`), so a clean clone on another machine or in CI cannot resolve the Flutter SDK path that `android/settings.gradle.kts:3-9` requires. The `flutter.versionName=1.1.0` and `flutter.versionCode=5` it carries are current, not stale (`pubspec.yaml:5`), so leave them alone when fixing this | Untrack the file, document the two properties in the setup section, and let each machine generate it |
| CFG-004 | `lib/core/services/firebase/firebase_options.dart:44` | `GIT-COMMIT`, `DATA-AUTH` | minor | The file is tracked although `.gitignore:61` names it as something to ignore, so the ignore rule has no effect and the project's Firebase web `apiKey` is in the tree; the repository's own policy classifies the file as sensitive | Either drop the ignore rule and keep the file deliberately (a Firebase client key is public by design), or untrack it and document the generation step; do not leave both |
| CFG-005 | `pubspec.yaml:33` | `DATA-PKG-4` | major | `firebase_core` is a runtime dependency, `firebase.json` configures a Firebase project and `firebase_options.dart` is committed, but nothing in `lib/` calls `Firebase.initializeApp`; the only reference is the doc comment inside the generated file, so the dependency and its config are dead weight in every build | Remove `firebase_core`, `firebase.json` and the generated options until a feature actually initializes Firebase, or wire the initializer in `AppInitializer` |
| CFG-006 | `pubspec.yaml:30` | `PROJ-DEP` | doc | `device_preview` sits in `dependencies`, not `dev_dependencies`, so a preview tool ships inside release builds; `project.md:44-50` does not list it at all, and the dependency list is the project's record of what is in use | Move it to `dev_dependencies` and add it to the project dependency list |
| CFG-007 | `.agents/standards/project.md:44` | `PROJ-DEP` | doc | The dependency list omits `flutter_localizations` (declared at `pubspec.yaml:13` and used at `lib/sana_app.dart:42`) and `device_preview`; ground rule 3 records both as doc violations rather than code changes | Add both to the list with the reason each is present |
| CFG-008 | `.agents/standards/project.md:24` | `PROJ-DEC` | doc | The project file answers "Generated files committed? n/a, no code generation in use", while two generated files are committed: `lib/core/services/firebase/firebase_options.dart` (FlutterFire CLI header) and `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` | State which generated files are committed and why, or untrack them |
| CFG-009 | `.agents/standards/project.md:18` | `PROJ-DEC` | doc | The per-project decisions name Firebase as the backend ("Notifications and platform config"), but no code initializes Firebase and notifications run entirely through `flutter_local_notifications` | Correct the row to what the app does, or record the Firebase plan as pending rather than chosen |
| CFG-010 | `pubspec.yaml:89` | `PERF-15` | minor | `shorebird.yaml` is listed as a Flutter asset, so the OTA build configuration is bundled into the app package where nothing reads it; Shorebird consumes it at build time only | Remove it from the `assets:` list |
| CFG-011 | `README.md:226` | `DOC-TRUTH` | minor | The License section says the project is distributed under the MIT License and points at a `LICENSE` file, and the badge links to `blob/rebuild/develop/LICENSE`; no `LICENSE` file exists in the repository | Add the licence file the README promises, or remove the section and the badge |
| CFG-012 | `README.md:8` | `DOC-TRUTH` | nit | The last-commit badge and the licence link both point at `rebuild/develop`, a branch that is not the one the shipped code lives on | Point them at the default branch |
| CFG-013 | `.gitattributes:4` | `DOC-PRINC` | nit | `*.html`, `*.css` and `*.js` are marked `linguist-vendored`, which also covers `web/index.html`, the app's only HTML entry point and a hand-maintained file with the splash markup | Narrow the pattern to the generated web output (`web/canvaskit/**`, `build/**`) |
| CFG-014 | `pubspec.yaml:44` | `PERF-15` | nit | `cupertino_icons` is declared and never imported anywhere in `lib/`; the icon set in use is `solar_icons_flutter` plus `flutter_islamic_icons` | Remove the dependency |
| CFG-015 | `pubspec.yaml:66` | `DOC-PRINC` | nit | `flutter_local_notifications` is pinned to an exact version (`22.3.0`) while every other dependency uses a caret range, so the pin is either deliberate and undocumented or an accident | Use the same constraint style, or record why this one is pinned |
| CFG-016 | `README.md:192` | `DOC-TRUTH` | minor | The Tech Stack block lists `Cloud Interface: Firebase (Core)` as a shipped interface; nothing in `lib/` calls `Firebase.initializeApp` and no initializer exists (`CFG-005`, `PLT-001`), so the root README advertises an integration the app does not have | Drop the line, or replace it with what the app actually uses (local notifications, Hive) |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `firebase.json:1` | `PROJ-DEC` | The file is well formed and matches `firebase_options.dart` (same project id and Android app id); the problem is that nothing initializes Firebase (CFG-005), not the config itself |
| `shorebird.yaml:7` | `PROJ-ENV` | The app id is present and the file says it holds nothing sensitive; the CLI reads it at build time, so keeping it in the repo is correct |
| `pubspec.yaml:103` | `PROJ-DEC` | `ios: true` in the launcher-icon and splash config is inert because the repo has no `ios/` folder, and the logo README records that explicitly |
| `pubspec.yaml:86` | `PERF-15` | The bundled assets are small and all used: `assets/fonts` 496K, `assets/json` 152K, `assets/svgs` 32K, and the 23 azkar JSON files match the 23 keys in `categories.json` |
| `.gitignore:55` | `GIT-COMMIT` | The secret block is real and works: no `.jks`, `key.properties`, `google-services.json`, `.env` or keystore file is tracked |
| `analysis_options.yaml:19` | `STYLE-TOOL` | `require_trailing_commas`, `prefer_single_quotes`, `prefer_final_locals` and `avoid_print` are enabled, which is part of what the standard asks for; only the strict flags and four lints are missing (CFG-001) |
| `README.md:126` | `DOC-PRINC` | The screenshot gallery resolves: all five feature and logo images referenced at the top exist at their stated paths |

## Notes for the next auditor

- CFG-001 is the known distorter recorded in the rule index: a clean `flutter analyze` proves nothing about casts, inference, raw types, dynamic calls, directive order or unawaited futures. Grep for those by hand in every other slice.
- CFG-003 and PLT-001 are the same build-configuration problem seen from two sides: the Android build depends on files that exist only on the author's machine.
- The `.gitignore` block that names `firebase_options.dart` and `android/local.properties` is otherwise sound; both entries are inert only because the files were committed before the rules were written.

# Violations — firebase

Scope: `lib/core/services/firebase/**` (1 file, 88 lines) and `test/core/services/firebase/**` (folder absent).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 1 |
| minor | 2 |
| nit | 1 |
| doc | 1 |
| **total** | **5** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| FB-001 | `lib/core/services/firebase/firebase_options.dart:1-88` | `DATA-FIREBASE` | major | Nothing in `lib/` imports this file and no code calls `Firebase.initializeApp` (`rg` over `lib/` and `test/` finds only the file itself), so the whole service folder is dead and `firebase_core` is an unused dependency in `pubspec.yaml:33`; the rule wants Firebase behind a service and initialized once in `AppInitializer` | Delete the folder and the dependency, or add the service and the `AppInitializer` step that uses this file |
| FB-002 | `firebase.json:8` | `STYLE-GEN` | minor | The FlutterFire config declares its Dart output as `lib/firebase_options.dart`, but the generated file sits at `lib/core/services/firebase/firebase_options.dart`; it was moved out of the generator's path, so the next `flutterfire configure` writes a second copy at the root and the two drift | Regenerate with the intended output path, or move the file back and delete the copy |
| FB-003 | `lib/core/services/firebase/firebase_options.dart:67`, `:76` | `PROJ-ID` | nit | The generated iOS and macOS options carry `iosBundleId` `com.korya.muslimapp` and `com.example.muslimApp`, while `project.md:8` fixes the bundle id as `com.sana.muslim.app` | Regenerate the options with the real bundle id (harmless today because iOS is not shipped, wrong the day it is) |
| FB-004 | `pubspec.yaml:33` | `DATA-PKG-5` | minor | `firebase_core` is declared but no entry in `docs/decisions.md` records the package, its version, the reason or the rejected alternative; `docs/backlog.md:11` still says the crash service is undecided | Record the decision, or drop the dependency with FB-001 |
| FB-005 | `.agents/standards/project.md:17` | `PROJ-DEC` | doc | The per-project decision table records "Backend / Firebase: Firebase (`firebase_core`, `firebase.json`)" with the reason "Notifications and platform config", but notifications are fully local (`flutter_local_notifications`) and no Firebase code runs, so the decision describes a backend the app does not have | Change the row to "none" (and the reason with it), or implement the service the row claims |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `firebase_options.dart:44`, `:54`, `:62`, `:71`, `:80` | `AGENTS-7` | Firebase API keys are explicitly not secrets (`data-and-integration.md`, auth section: `google-services.json` and friends are config, not secrets); they are also already public in the shipped bundle |
| `firebase_options.dart:1-2` | `AGENTS-10` | The file is FlutterFire CLI output with its own `ignore_for_file: type=lint` header and was not hand-edited; the misplacement is flagged in FB-002 instead |
| `firebase_options.dart:22-40` | `STYLE-SIZE` | The platform switch and the `UnsupportedError`s are generator output |
| `firebase_options.dart:43-87` | `PERF-15` | The options are `const` data; app-size cost comes from the dependency, which FB-001 covers |
| `test/core/services/firebase/` (absent) | `TEST-WHAT` | Generated configuration is not a test target |

## Notes for the next auditor

- `project.md:44` (the dependency list) omits `device_preview` and `flutter_localizations`, which are both in `pubspec.yaml`; ground rule 3 records that as a `project.md` doc violation, and it is not repeated here.
- `AppLogger`'s crash-reporting sink (`lib/core/utils/app_logger.dart:3-22`) is registered nowhere: `app_injector.dart:34` registers `const AppLogger()` with the default `NoopAppLoggerSink`, so the `report: true` path is inert. That is the `core-foundation` / `config` side of `docs/backlog.md:11`.
- If FB-001 is resolved by implementing Firebase, the service must follow `DATA-FIREBASE`: crash reporting and analytics initialized once in `AppInitializer`, off in debug.

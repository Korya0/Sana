# Violations — microphone

Scope: `lib/core/services/microphone/**` (2 files, 86 lines) and `test/core/services/microphone/**` (folder absent).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 1 |
| major | 0 |
| minor | 4 |
| nit | 2 |
| doc | 0 |
| **total** | **7** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| MIC-001 | `android/app/src/main/AndroidManifest.xml:1-24` | `DATA-PERM` | blocker | `android.permission.RECORD_AUDIO` is not declared anywhere in the manifest, so `ph.Permission.microphone.request()` can never be granted on Android: the Quran microphone flow always lands on denied or permanently-denied and cannot work on any device | Declare `RECORD_AUDIO` (a native change, so it needs the developer's approval) and re-verify the flow |
| MIC-002 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:8-9` | `STYLE-NAME` | minor | The implementation is named after the plugin (`PermissionHandlerMicrophonePermissionService`) where the naming table asks for `MicrophonePermissionServiceImpl`; the technology prefix is reserved for storage implementations | Rename to `MicrophonePermissionServiceImpl` and update `app_injector.dart:72-73` |
| MIC-003 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:14-66` | `STYLE-ORG` | minor | Three methods repeat the same `try / log / return default` block around one call each | Extract one guard helper at the boundary |
| MIC-004 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:68-74` | `DATA-PERM` | minor | `_mapStatus` folds `isRestricted` (iOS parental control, not changeable by the user) into `permanentlyDenied`, so the UI offers a settings button that cannot change the outcome | Give `restricted` its own status, or map it to `denied` with its own explanation |
| MIC-005 | `lib/core/services/microphone/` (structure) | `DATA-PLATFORM` | nit | Every other plugin in `core/services` is wrapped in a `*Platform` adapter (app icon, location, notifications); this service calls `permission_handler` inline, so the status mapping cannot be tested without the plugin and the folder has no contract/adapter/impl split | Split a `MicrophonePlatform` adapter from the service, as location does |
| MIC-006 | `test/core/services/microphone/` (missing folder) | `TEST-WHAT` | minor | The service has no test at all: the status mapping, the settings path and the error paths are unverified, and this is the only `core/services` folder besides `firebase` with no test file | Add tests with a fake platform once MIC-005 is split |
| MIC-007 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:24`, `:42` | `ARCH-ERR` | nit | A plugin failure on the permission surface is reported as `UnknownFailure`, while the sibling location and notification services use `PermissionFailure` for the same class of error | Use `PermissionFailure` for check and request failures |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `microphone_permission_service.dart:1-11` | `STYLE-NAME` | `MicrophonePermissionService` is a pure contract declared `abstract interface class`, and the enum sits beside it as the owner's aspect |
| `microphone_permission_service.dart:3` | `STYLE-MODERN` | The three-value enum is the right shape for a permission that can be permanently denied |
| `permission_handler_microphone_permission_service.dart:10-12` | `ARCH-DI-4` | The logger is constructor-injected, unlike the clipboard service |
| `permission_handler_microphone_permission_service.dart:52` | — | Returning success only when `openAppSettings` reports it opened, and `PermissionFailure` otherwise, matches the location service |

## Notes for the next auditor

- `lib/features/quran/presentation/views/quran_view.dart:304,522,552,568` resolves `sl<MicrophonePermissionService>()` inside a view, which `AGENTS-3` forbids; that call site belongs to `qibla-quran`.
- `permission_handler` is not recorded in `docs/decisions.md`; the package row is listed once, in `location.md` LOC-011.
- iOS is not shipped and `ios/` is absent, so `NSMicrophoneUsageDescription` has nowhere to be checked.

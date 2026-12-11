# Violations — clipboard

Scope: `lib/core/services/clipboard/**` (2 files, 47 lines) and `test/core/services/clipboard/**` (2 files, 163 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 4 |
| nit | 2 |
| doc | 0 |
| **total** | **6** |

## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| CLP-001 | `lib/core/services/clipboard/clipboard_service.dart:16-20` | `STYLE-LOG` | minor | The log message is the user-facing string `AppStrings.clipboardCopyError` ("تعذّر نسخ النص"), so a localised UI string is used as a log message and the entry never names the class or the operation | Log `'ClipboardService: copy failed'` with the error and stack trace, and keep the `AppStrings` value for the `Failure` only |
| CLP-002 | `lib/core/services/clipboard/clipboard_service.dart:8`, `:16` | `ARCH-DI-4`, `STYLE-LOG` | minor | The service builds its own `const AppLogger()` inside the method instead of taking one in the constructor, so the logger registered in the container (and any sink it will carry) is bypassed; every other service in `core/services` injects it | Take `AppLogger` as a constructor parameter and register the service in `app_injector` |
| CLP-003 | `lib/core/services/clipboard/clipboard_copy.dart:1-21` | `ARCH-FOLD` | minor | A `BuildContext` helper that shows a toast lives in `core/services/`, which the folder structure reserves for platform and infrastructure services; it depends on `AppToast` and on widgets, and cannot be used outside a UI tree | Move it to `core/utils/` (or `core/widgets/`) beside the other context helpers |
| CLP-004 | `lib/core/services/clipboard/clipboard_copy.dart:7-21` | `STYLE-SIZE` | nit | `copyText` returns `Future<bool>` and both call sites discard it (`zikr_item_card.dart:57`, `tasbeeh_item_card.dart:51`), so the return value is dead surface | Return `Future<void>`, or have a caller branch on the result |
| CLP-005 | `lib/core/services/clipboard/clipboard_service.dart:7-8` | `ARCH-DI-3` | nit | `ClipboardService` is a core service that is never registered in the container and is instead constructed at each call site through a default parameter, while every other core service is a lazy singleton | Register it in `app_injector` and inject it where `copyText` is called |
| CLP-006 | `test/core/services/clipboard/clipboard_copy_test.dart:25`, `clipboard_service_test.dart:8` | `TEST-4` | minor | No group per class: both files are flat `test`/`testWidgets` lists with no `group('copyText')` or `group('ClipboardService')` | Wrap each file's tests in one group |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `clipboard_copy.dart:11` | `STYLE-NAME` | A `const ClipboardService()` default parameter is a legal substitution seam and the tests use it |
| `clipboard_copy.dart:16` | `STYLE-ASYNC` | `context.mounted` is checked after the `await` before showing the toast |
| `clipboard_copy.dart:17` | `AGENTS-6` | The failure is shown through `AppToast`, not a `SnackBar` |
| `clipboard_service.dart:14`, `:21-23` | `STYLE-NAME` | `Result.success`/`Result.failure` are the documented const factories of the sealed `Result`, not a second naming scheme |
| `clipboard_service.dart:15` | `ARCH-ERR` | `on Object catch (error, stackTrace)` at the boundary with both values logged is the required form |
| `clipboard_service_test.dart:16-22` | `TEST-3` | The clipboard channel is mocked through the test messenger; no real platform call |
| `clipboard_copy_test.dart:10-23` | `TEST-2` | Hand-written fakes that `extend` the production class rather than a mock library |
| `clipboard_copy_test.dart:69` | `TEST-3` | The 3-second pump waits out the toast lifetime; it is a widget-clock advance, not a real sleep |

## Notes for the next auditor

- `copyText` is called from `lib/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart:57` and `.../tasbeeh/tasbeeh_item_card.dart:51`; whether those call sites handle the failure themselves belongs to `azkar-widgets-a` / `azkar-widgets-b`.
- There is no `docs/modules/services/clipboard/`; the gap is tracked in `docs/backlog.md:14`, so it is not listed as a violation here.

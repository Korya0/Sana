# Violations — clipboard

النطاق: `lib/core/services/clipboard/**` (ملفين، 47 سطر) و`test/core/services/clipboard/**` (ملفين، 163 سطر).<br>
Scope: `lib/core/services/clipboard/**` (2 files, 47 lines) and `test/core/services/clipboard/**` (2 files, 163 lines).<br>
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 3 |
| nit | 0 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| CLP-001 | `lib/core/services/clipboard/clipboard_service.dart:16-20` | `STYLE-LOG` | minor | رسالة الـ log هنا هي نفس الـ string اللي المستخدم بيشوفها `AppStrings.clipboardCopyError` (اللي بتقول «تعذّر نسخ النص»)، يعني فيه string معمول للـ UI مستخدم كرسالة log، والسطر ما بيقولش لا اسم الكلاس ولا العملية اللي فشلت<br>The log message is the user-facing string `AppStrings.clipboardCopyError` ("تعذّر نسخ النص"), so a localised UI string is used as a log message and the entry never names the class or the operation | اعمل log لـ `'ClipboardService: copy failed'` ومعاه الـ error والـ stack trace، وسيب قيمة `AppStrings` للـ `Failure` بس<br>Log `'ClipboardService: copy failed'` with the error and stack trace, and keep the `AppStrings` value for the `Failure` only |
| CLP-002 | `lib/core/services/clipboard/clipboard_service.dart:8`, `:16` | `ARCH-DI-4`, `STYLE-LOG` | minor | الـ service بيعمل `const AppLogger()` بنفسه جوه الميثود بدل ما ياخده في الـ constructor، فالـ logger اللي متسجل في الـ container (وأي sink هيشيله) بيتخطّى بالكامل؛ وكل service تانية في `core/services` بتاخده inject<br>The service builds its own `const AppLogger()` inside the method instead of taking one in the constructor, so the logger registered in the container (and any sink it will carry) is bypassed; every other service in `core/services` injects it | خد `AppLogger` كـ parameter في الـ constructor وسجّل الـ service في `app_injector`<br>Take `AppLogger` as a constructor parameter and register the service in `app_injector` |
| CLP-003 | `lib/core/services/clipboard/clipboard_copy.dart:1-21` | `ARCH-FOLD` | minor | فيه helper بياخد `BuildContext` وبيعرض toast وقاعد في `core/services/`، والفولدر ده محجوز في هيكل المشروع للـ platform وinfrastructure services؛ والـ helper بيعتمد على `AppToast` وعلى widgets، فمش ممكن تستخدمه بره شجرة الـ UI<br>A `BuildContext` helper that shows a toast lives in `core/services/`, which the folder structure reserves for platform and infrastructure services; it depends on `AppToast` and on widgets, and cannot be used outside a UI tree | انقله على `core/utils/` (أو `core/widgets/`) جنب باقي الـ context helpers<br>Move it to `core/utils/` (or `core/widgets/`) beside the other context helpers |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `clipboard_copy.dart:11` | `STYLE-NAME` | الـ default parameter اللي هو `const ClipboardService()` نقطة استبدال مشروعة والـ tests بتستخدمها فعلاً<br>A `const ClipboardService()` default parameter is a legal substitution seam and the tests use it |
| `clipboard_copy.dart:16` | `STYLE-ASYNC` | الـ `context.mounted` بيتفحص بعد الـ `await` وقبل ما الـ toast يظهر<br>`context.mounted` is checked after the `await` before showing the toast |
| `clipboard_copy.dart:17` | `AGENTS-6` | الفشل بيظهر عن طريق `AppToast`، مش `SnackBar`<br>The failure is shown through `AppToast`, not a `SnackBar` |
| `clipboard_service.dart:14`, `:21-23` | `STYLE-NAME` | `Result.success`/`Result.failure` هما الـ const factories الموثقة بتاعة الـ `Result` المسيّل، مش scheme تسمية تاني<br>`Result.success`/`Result.failure` are the documented const factories of the sealed `Result`, not a second naming scheme |
| `clipboard_service.dart:15` | `ARCH-ERR` | `on Object catch (error, stackTrace)` على الـ boundary مع log للقيمتين هو الشكل المطلوب<br>`on Object catch (error, stackTrace)` at the boundary with both values logged is the required form |
| `clipboard_service_test.dart:16-22` | `TEST-3` | قناة الـ clipboard معمولها mock عن طريق الـ test messenger؛ مفيش أي نداء حقيقي للـ platform<br>The clipboard channel is mocked through the test messenger; no real platform call |
| `clipboard_copy_test.dart:10-23` | `TEST-2` | fakes مكتوبة بإيد وبتعمل `extend` للكلاس الإنتاجي، مش mock library<br>Hand-written fakes that `extend` the production class rather than a mock library |
| `clipboard_copy_test.dart:69` | `TEST-3` | الـ pump بتاع 3 ثواني بيستنى عمر الـ toast يخلص؛ ده تقديم لساعة الـ widget، مش sleep حقيقي<br>The 3-second pump waits out the toast lifetime; it is a widget-clock advance, not a real sleep |

## Notes for the next auditor

- `copyText` بيتنادى من `lib/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart:57` ومن `.../tasbeeh/tasbeeh_item_card.dart:51`؛ إن كان الكول سايتس دي بتتعامل مع الفشل بنفسها، ده ملك `azkar-widgets-a` / `azkar-widgets-b`.<br>`copyText` is called from `lib/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart:57` and `.../tasbeeh/tasbeeh_item_card.dart:51`; whether those call sites handle the failure themselves belongs to `azkar-widgets-a` / `azkar-widgets-b`.
- مفيش `docs/modules/services/clipboard/`؛ الفجوة دي متتبعة في `docs/backlog.md:14`، فمش متسجلة كـ violation هنا.<br>There is no `docs/modules/services/clipboard/`; the gap is tracked in `docs/backlog.md:14`, so it is not listed as a violation here.

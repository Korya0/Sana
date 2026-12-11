# Violations — microphone

النطاق: `lib/core/services/microphone/**` (ملفين، 86 سطر) و`test/core/services/microphone/**` (الفولدر مش موجود).<br>
Scope: `lib/core/services/microphone/**` (2 files, 86 lines) and `test/core/services/microphone/**` (folder absent).<br>
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 4 |
| nit | 2 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| MIC-002 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:8-9` | `STYLE-NAME` | minor | التنفيذ مسمّى على اسم الـ plugin (`PermissionHandlerMicrophonePermissionService`) في حين إن جدول التسمية بيطلب `MicrophonePermissionServiceImpl`؛ وprefix التكنولوجيا محجوز لتنفيذات الـ storage<br>The implementation is named after the plugin (`PermissionHandlerMicrophonePermissionService`) where the naming table asks for `MicrophonePermissionServiceImpl`; the technology prefix is reserved for storage implementations | غيّر الاسم لـ `MicrophonePermissionServiceImpl` وحدّث `app_injector.dart:72-73`<br>Rename to `MicrophonePermissionServiceImpl` and update `app_injector.dart:72-73` |
| MIC-004 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:68-74` | `DATA-PERM` | minor | `_mapStatus` بيحط `isRestricted` (تحكم أبوي في iOS، المستخدم مش قادر يغيّره) جوّه `permanentlyDenied`، فالـ UI بيعرض زرار settings وهو أصلاً مش قادر يغيّر النتيجة<br>`_mapStatus` folds `isRestricted` (iOS parental control, not changeable by the user) into `permanentlyDenied`, so the UI offers a settings button that cannot change the outcome | ادي `restricted` status لوحده، أو اعملها map على `denied` مع تفسير مخصص ليها<br>Give `restricted` its own status, or map it to `denied` with its own explanation |
| MIC-005 | `lib/core/services/microphone/` (structure) | `DATA-PLATFORM` | nit | كل plugin تاني في `core/services` ملفوف في adapter من نوع `*Platform` (app icon، location، notifications)؛ الـ service ده بينادي `permission_handler` على طول، فمش ممكن تعمل test للـ status mapping من غير الـ plugin، والفولدر مفيهوش تقسيم contract/adapter/impl<br>Every other plugin in `core/services` is wrapped in a `*Platform` adapter (app icon, location, notifications); this service calls `permission_handler` inline, so the status mapping cannot be tested without the plugin and the folder has no contract/adapter/impl split | افصل adapter اسمه `MicrophonePlatform` عن الـ service، زي ما الـ location عامل<br>Split a `MicrophonePlatform` adapter from the service, as location does |
| MIC-006 | `test/core/services/microphone/` (missing folder) | `TEST-WHAT` | minor | الـ service مالوش أي test خالص: الـ status mapping ومسار الـ settings ومسارات الأخطاء كلهم غير متحققين، وده الفولدر الوحيد في `core/services` غير `firebase` اللي مفيهوش test file<br>The service has no test at all: the status mapping, the settings path and the error paths are unverified, and this is the only `core/services` folder besides `firebase` with no test file | ضيف tests بـ fake platform بعد ما MIC-005 يتفصل<br>Add tests with a fake platform once MIC-005 is split |
| MIC-007 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:24`, `:42` | `ARCH-ERR` | nit | فشل الـ plugin في سطح الـ permission بيتبلّغ عنه كـ `UnknownFailure`، في حين إن الـ location والـ notification services بيستخدموا `PermissionFailure` لنفس نوع الخطأ<br>A plugin failure on the permission surface is reported as `UnknownFailure`, while the sibling location and notification services use `PermissionFailure` for the same class of error | استخدم `PermissionFailure` لفشل الـ check والـ request<br>Use `PermissionFailure` for check and request failures |
| MIC-008 | `lib/core/services/microphone/permission_handler_microphone_permission_service.dart:53-55`, `:62-64` | `ARCH-ERR` | minor | «شاشة الإعدادات مفتحتش» بترجع `PermissionFailure` في المسارين، في حين إن الـ location service بيرجع `GeneralFailure(locationSettingsError)` لنفس الحالة بالظبط (`location_service_impl.dart:107-111`، `:132-136`). يعني نفس نوع الفشل معناه «permission denied» في service، و«settings مفتحتش» في التاني، فأي شاشة بتعرض مسار الإعدادات على `PermissionFailure` هتعرضه لمحاولة فتح فاشلة<br>"The settings screen did not open" is returned as a `PermissionFailure` on both paths, while the location service returns `GeneralFailure(locationSettingsError)` for the identical case (`location_service_impl.dart:107-111`, `:132-136`). The same failure type therefore means "permission denied" in one service and "settings did not open" in the other, so a screen that offers the settings route on `PermissionFailure` offers it for a failed launch | ارجع `GeneralFailure` من فرعي الـ settings، زي الـ location، وسيب `PermissionFailure` لسطح الـ check والـ request<br>Return `GeneralFailure` from both settings branches, matching location, and keep `PermissionFailure` for the check and request surfaces |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `android/app/src/main/AndroidManifest.xml` | `DATA-PERM` | `RECORD_AUDIO` متعرّف في `packages/quran_library/android/src/main/AndroidManifest.xml:9`، والباقة path dependency ومعاها Android plugin، فالـ manifest merger بيضيفه للـ app ومسار المايك شغال. إن الـ app مش معرّف permission هي معتمدة عليها دي هشاشة، متسجلة هنا مش كـ violation<br>`RECORD_AUDIO` is declared in `packages/quran_library/android/src/main/AndroidManifest.xml:9`, and the package is a path dependency with an Android plugin, so the manifest merger adds it to the app and the mic flow works. The app not declaring a permission it depends on is a fragility, recorded here rather than as a violation |
| `microphone_permission_service.dart:1-11` | `STYLE-NAME` | `MicrophonePermissionService` عقد صافي متعرّف `abstract interface class`، والـ enum قاعد جنبه كـ aspect ملك صاحبه<br>`MicrophonePermissionService` is a pure contract declared `abstract interface class`, and the enum sits beside it as the owner's aspect |
| `microphone_permission_service.dart:3` | `STYLE-MODERN` | الـ enum بتلات قيم هو الشكل الصح لـ permission ممكن تبقى permanently denied<br>The three-value enum is the right shape for a permission that can be permanently denied |
| `permission_handler_microphone_permission_service.dart:10-12` | `ARCH-DI-4` | الـ logger داخل بالـ constructor injection، عكس الـ clipboard service<br>The logger is constructor-injected, unlike the clipboard service |
| `permission_handler_microphone_permission_service.dart:52` | — | إنك ترجع success بس لما `openAppSettings` يقول إنها فتحت ده الشكل الصح، بس نوع الفشل مش زي الـ location service: الـ location بيرجع `GeneralFailure(locationSettingsError)` لنفس الحالة (`location_service_impl.dart:107-111`)، فالاختلاف متسجل في MIC-008<br>Returning success only when `openAppSettings` reports it opened is the right shape, but the failure type is not the location service's: location returns `GeneralFailure(locationSettingsError)` for the same case (`location_service_impl.dart:107-111`), so the divergence is filed as MIC-008 |

## Notes for the next auditor

- `lib/features/quran/presentation/views/quran_view.dart:304,522,552,568` بيعمل resolve لـ `sl<MicrophonePermissionService>()` جوه view، وده `AGENTS-3` مانعه؛ والكول سايت ده ملك `qibla-quran`.<br>`lib/features/quran/presentation/views/quran_view.dart:304,522,552,568` resolves `sl<MicrophonePermissionService>()` inside a view, which `AGENTS-3` forbids; that call site belongs to `qibla-quran`.
- `permission_handler` مش مسجلة في `docs/decisions.md`؛ وصف الباقة متسجل مرة واحدة في `docs/docs_root.md` `DRO-001`.<br>`permission_handler` is not recorded in `docs/decisions.md`; the package row is listed once, in `docs/docs_root.md` `DRO-001`.
- iOS مش بيتشحن وفولدر `ios/` مش موجود، فـ `NSMicrophoneUsageDescription` مفيش مكان تتحقق فيه.<br>iOS is not shipped and `ios/` is absent, so `NSMicrophoneUsageDescription` has nowhere to be checked.

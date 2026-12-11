# Violations — firebase

النطاق: `lib/core/services/firebase/**` (ملف واحد، 88 سطر) و`test/core/services/firebase/**` (الفولدر مش موجود).<br>
Scope: `lib/core/services/firebase/**` (1 file, 88 lines) and `test/core/services/firebase/**` (folder absent).<br>
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 1 |
| minor | 1 |
| nit | 1 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| FB-001 | `lib/core/services/firebase/firebase_options.dart:1-88` | `DATA-FIREBASE` | major | مفيش أي `import` للملف ده جوه `lib/`، ومفيش كود بينادي `Firebase.initializeApp` (لو شغّلت `rg` على `lib/` و`test/` هتلاقي الملف نفسه وبس)، يعني فولدر الـ service كله ميت و`firebase_core` باقة رايحة من غير استخدام في `pubspec.yaml:33`، والقاعدة عايزة Firebase تفضل ورا service وتتعمل initialize مرة واحدة في `AppInitializer`<br>Nothing in `lib/` imports this file and no code calls `Firebase.initializeApp` (`rg` over `lib/` and `test/` finds only the file itself), so the whole service folder is dead and `firebase_core` is an unused dependency in `pubspec.yaml:33`; the rule wants Firebase behind a service and initialized once in `AppInitializer` | امسح الفولدر والباقة خالص، أو ضيف الـ service وخطوة `AppInitializer` اللي بتستخدم الملف ده؛ ونفس الشيل ده بيغطي `firebase.json` و`firebase_options.dart` اللي في root الريبو، لأن الاتنين متكومتين ومحدش بيقراهم (`CFG-005`، مدموج هنا)<br>Delete the folder and the dependency, or add the service and the `AppInitializer` step that uses this file. The same removal covers `firebase.json` and `firebase_options.dart` at the repo root: both are committed and nothing reads them (`CFG-005`, folded here) |
| FB-002 | `firebase.json:12` | `STYLE-GEN` | minor | إعدادات FlutterFire بتقول إن مخرج الـ Dart هو `lib/firebase_options.dart`، بس الملف المتولّد قاعد في `lib/core/services/firebase/firebase_options.dart`؛ يعني اتحرك بره مسار الـ generator، فأول ما تشغّل `flutterfire configure` تاني هيكتب نسخة تانية في الـ root والنسختين هيبعدوا عن بعض<br>The FlutterFire config declares its Dart output as `lib/firebase_options.dart`, but the generated file sits at `lib/core/services/firebase/firebase_options.dart`; it was moved out of the generator's path, so the next `flutterfire configure` writes a second copy at the root and the two drift | أعد التوليد بمسار المخرج الصح، أو رجّع الملف لمكانه وامسح النسخة التانية<br>Regenerate with the intended output path, or move the file back and delete the copy |
| FB-003 | `lib/core/services/firebase/firebase_options.dart:67`, `:76` | `PROJ-ID` | nit | الـ options المتولّدة لـ iOS وmacOS شايلة `iosBundleId` بقيمة `com.korya.muslimapp` و`com.example.muslimApp`، في حين إن `project.md:8` مثبّت الـ bundle id على `com.sana.muslim.app`<br>The generated iOS and macOS options carry `iosBundleId` `com.korya.muslimapp` and `com.example.muslimApp`, while `project.md:8` fixes the bundle id as `com.sana.muslim.app` | أعد توليد الـ options بالـ bundle id الحقيقي (مش مضرة دلوقتي لأن iOS مش بيتشحن، بس هتبقى غلط أول يوم يتشحن فيه)<br>Regenerate the options with the real bundle id (harmless today because iOS is not shipped, wrong the day it is) |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `firebase_options.dart:44`, `:54`, `:62`, `:71`, `:80` | `AGENTS-7` | مفاتيح Firebase API مش أسرار بالتصريح (`data-and-integration.md`، قسم auth: `google-services.json` وأخواتها إعدادات مش أسرار)، وكمان هي أصلاً ظاهرة في الـ bundle اللي بيتشحن<br>Firebase API keys are explicitly not secrets (`data-and-integration.md`, auth section: `google-services.json` and friends are config, not secrets); they are also already public in the shipped bundle |
| `firebase_options.dart:1-2` | `AGENTS-10` | الملف ده مخرج FlutterFire CLI وعنده هيدر `ignore_for_file: type=lint` بتاعه، ومحدش عدّله بإيده؛ ومشكلة المكان الغلط متسجلة في FB-002 بدل كده<br>The file is FlutterFire CLI output with its own `ignore_for_file: type=lint` header and was not hand-edited; the misplacement is flagged in FB-002 instead |
| `firebase_options.dart:22-40` | `STYLE-SIZE` | الـ switch بتاع المنصات والـ `UnsupportedError`s كلهم مخرج الـ generator<br>The platform switch and the `UnsupportedError`s are generator output |
| `firebase_options.dart:43-87` | `PERF-15` | الـ options عبارة عن بيانات `const`، وتكلفة حجم الـ app جاية من الباقة نفسها، وده اللي FB-001 بيغطيه<br>The options are `const` data; app-size cost comes from the dependency, which FB-001 covers |
| `test/core/services/firebase/` (absent) | `TEST-WHAT` | الإعدادات المتولّدة مش حاجة تتعملها `test`<br>Generated configuration is not a test target |

## Notes for the next auditor

- عيوب الـ docs في المنطقة دي ملك `docs/docs_services.md`؛ اتنقل له صف doc واحد (واحد اتسجل جديد، والباقي كان موجود أصلاً).<br>Doc defects for this area are owned by `docs/docs_services.md`; 1 doc row(s) moved there (1 filed as new, the rest already existed).
- `project.md:44` (قائمة الباقات) ناسي `device_preview` و`flutter_localizations`، والاتنين موجودين في `pubspec.yaml`؛ والقاعدة رقم 3 بتحسبها doc violation على `project.md`، فمش متكررة هنا.<br>`project.md:44` (the dependency list) omits `device_preview` and `flutter_localizations`, which are both in `pubspec.yaml`; ground rule 3 records that as a `project.md` doc violation, and it is not repeated here.
- الـ crash-reporting sink بتاع `AppLogger` (`lib/core/utils/app_logger.dart:3-22`) مش متسجل في أي حتة: `app_injector.dart:34` بيسجل `const AppLogger()` بالـ `NoopAppLoggerSink` الافتراضي، فمسار `report: true` ميت. وده الجانب بتاع `core-foundation` / `config` من `docs/backlog.md:11`.<br>`AppLogger`'s crash-reporting sink (`lib/core/utils/app_logger.dart:3-22`) is registered nowhere: `app_injector.dart:34` registers `const AppLogger()` with the default `NoopAppLoggerSink`, so the `report: true` path is inert. That is the `core-foundation` / `config` side of `docs/backlog.md:11`.
- لو FB-001 اتحل بتطبيق Firebase فعلاً، فالـ service لازم يمشي على `DATA-FIREBASE`: crash reporting وanalytics يتعملهم initialize مرة واحدة في `AppInitializer`، ومطفيين في debug.<br>If FB-001 is resolved by implementing Firebase, the service must follow `DATA-FIREBASE`: crash reporting and analytics initialized once in `AppInitializer`, off in debug.

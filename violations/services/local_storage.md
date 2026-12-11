# Violations — local_storage

النطاق: `lib/core/services/local_storage/**` (3 ملفات، 73 سطر) و`test/core/services/local_storage/**` (ملف واحد، 30 سطر).<br>
Scope: `lib/core/services/local_storage/**` (3 files, 73 lines) and `test/core/services/local_storage/**` (1 file, 30 lines).<br>
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 4 |
| nit | 1 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| LST-001 | `lib/core/services/local_storage/hive_key_value_store.dart:23` | `DATA-STORAGE` | minor | `read<T>` بيعمل `_box.get(key) as T?` من غير أي فحص للـ type: أي قيمة متخزنة بنوع تاني هترمي `TypeError` في وش اللي بينادي بدل ما ترجع null، و`ThemeCubit.loadSavedTheme` بيقرأ من غير try، فقيمة واحدة بقت على نوع تاني كفاية إنها توقّع الـ startup<br>`read<T>` does `_box.get(key) as T?`, an unchecked cast: a value stored under another type throws a `TypeError` into the caller instead of returning null, and `ThemeCubit.loadSavedTheme` reads without a try, so one drifted value crashes startup | افحص الـ runtime type وارجع null (مع log مرة واحدة) لو مش متطابق<br>Check the runtime type and return null (logging once) on a mismatch |
| LST-002 | `lib/core/services/local_storage/hive_key_value_store.dart:30`, `:33-35` | `CR-ARCH` | minor | `contains` و`clear` أعضاء public بره عقد `AppKeyValueStore` ومحدش بينادي عليهم لا في `lib/` ولا في `test/`<br>`contains` and `clear` are public members outside the `AppKeyValueStore` contract and have no caller in `lib/` or `test/` | امسح الاتنين، أو ضيفهم للعقد أول ما يبقى فيه consumer محتاجهم<br>Delete both, or add them to the contract when a consumer needs them |
| LST-003 | `lib/core/services/local_storage/hive_key_value_store.dart:11-15` | `DATA-STORAGE` | minor | `open()` مالوش مسار فشل: box باظ أو متقفل بيرمي بره `setupCoreDependencies`، فالـ app ما بيفتحش خالص ومفيش أي fallback ولا backup<br>`open()` has no failure path: a corrupt or locked box throws out of `setupCoreDependencies`, so the app never starts and no fallback or backup exists | امسك الـ error، اعمل log، وارجع لـ box فاضي (أو أعد إنشاء الـ box) عشان الـ startup يعدي<br>Catch, log, and fall back to an empty box (or recreate the box) so startup survives |
| LST-004 | `test/core/services/local_storage/` (missing file) | `TEST-4` | minor | التنفيذ الوحيد لـ `AppKeyValueStore` مالوش أي test؛ `app_storage_keys_test.dart` بيثبّت نصوص الـ keys بس، ومفيش حاجة بتجرّب read/write/delete. والكلاس زي ما هو مكتوب مش ممكن يتعمله test أصلاً: الـ constructor private و`open()` هو اللي بيعمل الـ I/O<br>The only `AppKeyValueStore` implementation has no test; `app_storage_keys_test.dart` pins the key strings but nothing exercises read/write/delete. The class cannot be tested as written either: the constructor is private and `open()` does the I/O | ضيف constructor متاح للـ test بياخد `Box`، وغطّي read/write/delete وكمان مسار عدم تطابق الـ type<br>Add a test-visible constructor that takes a `Box` and cover read/write/delete plus the type-mismatch path |
| LST-005 | `lib/core/services/local_storage/app_storage_keys.dart:16`, `:11-13` | `STYLE-KEYS` | nit | اسمين بقوا مش مطابقين للداتا اللي جوّاهم: `customAzkar` شايل ليستة الـ categories المخصصة (اللي بيكتبها `custom_category_local_data_source_impl`)، ومفاتيح `reading*` هي إعدادات الـ tasbeeh/reader اللي بيكتبها `azkar_tasbeeh_settings_repository_impl`<br>Two names no longer match their data: `customAzkar` holds the custom *categories* list (written by `custom_category_local_data_source_impl`), and the `reading*` keys are the tasbeeh/reader settings written by `azkar_tasbeeh_settings_repository_impl` | سيب القيم زي ما هي، وسمّي الأعضاء على المفاهيم اللي شايلينها، وسجّل الـ rename لأن القيم المخزنة ممنوع تتغير<br>Keep the values, rename the members to the concepts they hold, and note the rename since the stored values must not change |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `app_storage_keys.dart:1-2` | `STYLE-NAME` | حامل الـ constants هنا `class` عادي بـ constructor private، وده الـ tier الموثق<br>A constant holder is a plain `class` with a private constructor, the documented tier |
| `app_storage_keys.dart:5-26` | `STYLE-KEYS` | الأعضاء camelCase والقيم `snake_case`، وكلها مثبتة في `app_storage_keys_test.dart`؛ والمفتاحين بتوع الـ notifications اللي قاعدين في حتة تانية متسجلين في NTF-010<br>camelCase members with `snake_case` values, all pinned by `app_storage_keys_test.dart`; the two notification keys that live elsewhere are flagged in NTF-010 |
| `app_key_value_store.dart:1` | `STYLE-NAME` | `AppKeyValueStore` عقد صافي متعرّف `abstract interface class`، زي ما الـ standard بيطلب<br>`AppKeyValueStore` is a pure contract declared `abstract interface class`, as the standard requires |
| `app_key_value_store.dart:2`, `:5`, `:8` | `STYLE-COMMENT` | `code-style.md:95` بيطلب «short purpose comment فوق كل method» في الـ data والـ domain، والتلات labels اللي كل واحد سطر هما العُرف ده بالظبط؛ وكل عقد جنبه شايل نفس الحاجة (`location_service.dart:5-20`، `location_platform.dart:4-19`، `notification_platform.dart:4-30`، `notification_store.dart:4-7`، `battery_optimization_platform.dart:2-5`). مسحهم هيكسر العُرف الموثق في ملف واحد ويسيب عشرة تانيين<br>`code-style.md:95` asks for "a short purpose comment above each method" in data and domain, and the three one-line labels are that convention; every sibling contract carries the same (`location_service.dart:5-20`, `location_platform.dart:4-19`, `notification_platform.dart:4-30`, `notification_store.dart:4-7`, `battery_optimization_platform.dart:2-5`). Deleting them would break the documented convention in one file and leave ten others |
| `hive_key_value_store.dart:8` | `STYLE-SIZE` | `Box<dynamic>` نوع Hive نفسه؛ الـ store مش قادر يهرب منه، ومفيش `dynamic` بيتسرب بره الـ boundary غير من `read<T>` (LST-001)<br>`Box<dynamic>` is Hive's own type; the store cannot avoid it, and no `dynamic` leaks past the boundary except through `read<T>` (LST-001) |
| `hive_key_value_store.dart:19` | `DATA-STORAGE` | الكتابة بتمشي على الـ async API بتاع الـ box نفسه، فمش على المسار الحرج للـ UI isolate<br>Writes go through the box's own async API, so they are not on the UI isolate's critical path |
| `app_storage_keys_test.dart:6-28` | `TEST-1` | تثبيت قيم الـ keys المخزنة سلوك: أي rename للقيمة بيكسر الداتا الموجودة<br>Pinning stored key values is behaviour: renaming a value breaks existing data |

## Notes for the next auditor

- `HiveKeyValueStore` متسجل مرتين في `core/di/app_injector.dart:37-38` (مرة بالنوع الحقيقي ومرة كـ `AppKeyValueStore`)، و`ThemeCubit` بيعتمد على النوع الحقيقي (`theme_cubit.dart:16`)؛ وشكل الـ DI ده ملك `core-foundation`.<br>`HiveKeyValueStore` is registered twice in `core/di/app_injector.dart:37-38` (as the concrete type and as `AppKeyValueStore`), and `ThemeCubit` depends on the concrete type (`theme_cubit.dart:16`); the DI shape belongs to `core-foundation`.
- `VersionedListStore` (`lib/features/azkar/data/data_sources/versioned_list_store.dart`) هو الطبقة اللي بتنفذ غلاف `{version, items}` والـ backup مرة واحدة للداتا اللي مش مقروءة؛ ومتعمولها test في `test/features/azkar/data/data_sources/versioned_list_store_test.dart`، مش هنا (`azkar-data-domain`).<br>`VersionedListStore` (`lib/features/azkar/data/data_sources/versioned_list_store.dart`) is the layer that implements the `{version, items}` envelope and the one-time unreadable backup; it is tested in `test/features/azkar/data/data_sources/versioned_list_store_test.dart`, not here (`azkar-data-domain`).
- مفيش `docs/modules/services/local_storage/`؛ الفجوة دي متتبعة في `docs/backlog.md:14`، فمش متسجلة كـ violation هنا.<br>There is no `docs/modules/services/local_storage/`; the gap is tracked in `docs/backlog.md:14`, so it is not listed as a violation.

# docs root violations

- Owner: `tests-docs-config`
- Scope: `docs/decisions.md` و`docs/backlog.md` و`docs/modules/README.md` و`docs/_templates/spec.md` و`docs/_templates/feature_readme.md`<br>`docs/decisions.md`, `docs/backlog.md`, `docs/modules/README.md`, `docs/_templates/spec.md`, `docs/_templates/feature_readme.md`
- Size: 5 files, 145 lines
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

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
| DRO-001 | `docs/decisions.md:1` | `DATA-PKG-5` | major | سجل قرارات المشروع فيه مدخلين (playbook migration، وقيم render بتاعة salawat) ومفيش قرار package، في حين إن `pubspec.yaml` شايل حوالي دستة باكدجات مضافة (go_router، flutter_bloc، get_it، get، hive_flutter، firebase_core، geolocator، sensors_plus، permission_handler، flutter_local_notifications، timezone، flutter_timezone، flutter_svg، solar_icons_flutter، flutter_islamic_icons، skeletonizer، toastification، flutter_animate، device_preview، quran_library). و`data-and-integration.md:57` و`documentation.md:52` بيطلبوا إن إضافة أي باكدج تتسجل هنا<br>The project decision log holds two entries (playbook migration, salawat render values) and no package decision, while `pubspec.yaml` carries about a dozen added packages (go_router, flutter_bloc, get_it, get, hive_flutter, firebase_core, geolocator, sensors_plus, permission_handler, flutter_local_notifications, timezone, flutter_timezone, flutter_svg, solar_icons_flutter, flutter_islamic_icons, skeletonizer, toastification, flutter_animate, device_preview, quran_library). `data-and-integration.md:57` and `documentation.md:52` require package additions to be logged here | سجّل قرار لكل باكدج (أو قرار مجمّع واحد) بسبب اختياره وإيه اللي اترفض. `FB-004` و`LST-007` و`LOC-011` و`NTF-033` كلهم مطويين هنا: نفس سجل القرارات الفاضي، باكدج باكدج. و`FB-004` كان شايل كمان إن `docs/backlog.md:11` لسه بيقول إن خدمة الـ crash مش محسومة<br>Log one decision per package (or one grouped decision) with the reason it was chosen and what was rejected. `FB-004`, `LST-007`, `LOC-011` and `NTF-033` all folded here: the same empty decision log, one package at a time. `FB-004` also carried that `docs/backlog.md:11` still says the crash service is undecided |
| DRO-004 | `docs/backlog.md:3` | `DOC-TRUTH` | minor | الـ backlog لسه شايل "inventory every screen state and capture a documentation screenshot per state before the next merge"، في حين إن كل feature spec معلّم "capture screenshots for every screen and state" كـ `[x]`؛ والجملتين مش ممكن يوصفوا الحالة الحالية مع بعض<br>The backlog still carries "inventory every screen state and capture a documentation screenshot per state before the next merge", while every feature spec marks "capture screenshots for every screen and state" as `[x]`; the two statements cannot both describe the current state | بدّل البند العام باللي ناقص فعلاً (قائمة "not captured yet" في README الـ azkar وفريمات الـ tasmee والـ microphone)<br>Replace the blanket item with what is actually outstanding (the azkar README's "not captured yet" list and the tasmee/microphone frames) |
| DRO-006 | `docs/_templates/spec.md:1`, `docs/_templates/feature_readme.md:1` | `DOC-PRINC` | nit | التemplateين اختلفوا عن الملفات اللي بيولّدوها: كل spec مشحون شايل سطر تاريخ `**Revised:**` وNote، وكل README مشحون شايل أقسام Testing وVerification، ومفيش في التemplateين حاجة منهم<br>Both templates have drifted from the files they generate: every shipped spec carries a `**Revised:**` history line and a Note, and every shipped README carries Testing and Verification sections, while neither template has them | وصّل التemplateين للشكل اللي الـ specs والـ READMEs الحقيقية بتستخدمه<br>Bring the templates up to the shape the real specs and READMEs use |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `docs/decisions.md:14` | `DOC-DEC` | D-002 اتشاف على الكود: `AppSize.icon12` و`AppSize.icon20` وصف `primary`/`textOnPrimary` كلهم موجودين، والمدخل مسجّل خلاص إن `surfaceBrandMuted` اتشال، فهو محدّث مش قديم<br>D-002 was checked against the code: `AppSize.icon12`, `AppSize.icon20` and the `primary`/`textOnPrimary` row fill all exist, and the entry already records that `surfaceBrandMuted` was removed, so it is current rather than stale |
| `docs/backlog.md:6` | `DOC-TRUTH` | بند الـ integration-test مطابق للريبو: `integration_test/` غايب (مسجل مرة واحدة في `tests/conventions.md` TST-010)<br>The integration-test item matches the repository: `integration_test/` is absent (recorded once in `tests/conventions.md` TST-010) |
| `docs/backlog.md:9` | `DOC-TRUTH` | بند الـ logging مطابق للكود: مفيش `print` ولا `debugPrint` فاضل في `lib/`، فالبند المفتوح فجوة حقيقية مش ملاحظة قديمة<br>The logging item matches the code: no `print` or `debugPrint` remains in `lib/`, so the open item is a real gap, not a stale note |
| `docs/modules/README.md:25` | `DOC-LAYOUT` | قائمة "not documented yet" مطابقة لـ `lib/core/services/`: clipboard وfirebase وlocal_storage وmicrophone وvolume_buttons ملهمش README، في حين إن app_icon وlocation وnotifications ليهم<br>The "not documented yet" list matches `lib/core/services/`: clipboard, firebase, local_storage, microphone and volume_buttons have no README, while app_icon, location and notifications do |
| `docs/_templates/spec.md:28` | `DOC-SPEC-7` | الtemplate فعلاً بيخلص بـ Quality assurance Part، زي ما القاعدة بتطلب<br>The template does end with a Quality assurance Part, as the rule requires |
| `README.md` | `DOC-*` | README الـ root بيتحاكم في `config/config.md`، حسب تكليف الـ auditor، مش هنا<br>The root README is judged in `config/config.md`, per the auditor brief, not here |
| `docs/decisions.md:5` | `DOC-DEC` | D-001 بيسجّل الترحيل من `docs/rules/`؛ والفولدر ده راح و`.agents/standards/` في مكانه، فالقرار بيوصف الريبو صح<br>D-001 records the migration from `docs/rules/`; that folder is gone and `.agents/standards/` is in place, so the decision describes the repository correctly |

## Notes for the next auditor

- الفجوة الهيكلية هنا (DRO-001) ليها وشين: سجل المشروع عمره ما استخدم للباكدجات ولا لـ architecture overrides، بس للـ playbook migration وانحراف بصري واحد.<br>The structural gap here (DRO-001) has two faces: the project log has never been used for packages or architecture overrides, only for the playbook migration and one visual deviation.
- قرارات الـ features عايشة في READMEs بتاعة الـ features وفي `docs/modules/features/azkar/decisions.md`، واللي `documentation.md:52` بيسمح بيه؛ وسجل المشروع للاختيارات اللي على مستوى المشروع بس.<br>Feature-scoped decisions live in the feature READMEs and `docs/modules/features/azkar/decisions.md`, which `documentation.md:52` allows; the project log is for project-wide choices only.
- `docs/backlog.md` هو المكان الوحيد اللي بيتابع فيه الـ integration suite الناقص؛ وspecs الـ features بتناقضه (شوف `docs/docs_features.md` DFT-010 وDFT-017).<br>`docs/backlog.md` is the only place the missing integration suite is tracked; the per-feature specs contradict it (see `docs/docs_features.md` DFT-010 and DFT-017).

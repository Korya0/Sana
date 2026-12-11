# assets violations

- Owner: `tests-docs-config`
- Scope: تسمية `assets/` ومسح الأسرار، وتسمية `screenshots/` على `documentation.md`<br>`assets/` naming and secret scan, `screenshots/` naming against `documentation.md`
- Size: `assets/` 39 files (fonts 2, json 24, native 10, svgs 3), `screenshots/` 140 files in 5 folders
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

Second pass (2026-12-11): an independent reviewer's delta was verified against the code and applied. The `Size` line overcounted the tree: `assets/` holds 39 files, which is what its own breakdown sums to; the rows are unchanged.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 1 |
| nit | 1 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| AST-001 | `docs/modules/features/azkar/README.md:163` | `DOC-SHOTS` | minor | ست حالات azkar الـ README نفسه بيسردها كـ "not captured yet" ملهمش فريم في `screenshots/azkar/` (`edit_target_count_sheet`، `home_options_sheet_volume_button_enabled`، `reminder_sheet_exact_alarm`، `reminder_sheet_permission_required`، `reminder_sheet_permission_denied`، `tasbeeh_error`)، في حين إن الـ spec معلّم "capture screenshots for every azkar screen and state" كـ `[x]`<br>Six azkar states the README itself lists as "not captured yet" have no frame in `screenshots/azkar/` (`edit_target_count_sheet`, `home_options_sheet_volume_button_enabled`, `reminder_sheet_exact_alarm`, `reminder_sheet_permission_required`, `reminder_sheet_permission_denied`, `tasbeeh_error`), while the spec marks "capture screenshots for every azkar screen and state" as `[x]` | صوّر الست فريمات، أو شيل علامة الـ spec وسيب القائمة كشغل ناقص<br>Take the six frames, or uncheck the spec line and keep the list as the outstanding work |
| AST-002 | `assets/fonts/cairo/Cairo-VariableFont_slnt,wght.ttf:1`, `assets/fonts/amiri_quran/AmiriQuran-Regular.ttf:1` | `STYLE-NAME` | nit | أسماء ملفات الـ assets المفروض تكون `snake_case`؛ وملفين الفونت لسه بأسماء الـ vendor بالـ PascalCase، وملف Cairo زيادة على كده شايل comma، واللي بيكسر تعامل shell والأدوات الساذجة مع المسار<br>Asset file names are supposed to be `snake_case`; both font files keep the vendor's PascalCase names and the Cairo file additionally carries a comma, which breaks naive shell and tooling handling of the path | غيّر الأسماء لـ `cairo_variable.ttf` و`amiri_quran_regular.ttf` وحدّث `pubspec.yaml:95` و`:99`<br>Rename to `cairo_variable.ttf` and `amiri_quran_regular.ttf` and update `pubspec.yaml:95` and `:99` |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `screenshots/**` (all 140 files) | `DOC-SHOTS` | كل ملف مطابق لـ `<screen>_<state>_<light\|dark>.png` من غير استثناء، والخمس فولدرات مطابقين للخمس features والخدمات الموثّقة، وكل ملف متشاور عليه بالاسم من README أو spec<br>Every file matches `<screen>_<state>_<light\|dark>.png` with no exception, the five folders map to the five documented features and services, and every file is referenced by name from a README or a spec |
| `screenshots/**` | `DOC-SHOTS` | مفيش فريم زايد: مسح md5 على الـ 140 صورة بيرجّع صفر مجموعات مكررة، فمفيش حاجة إعادة حفظ لحالة تانية<br>No frame is redundant: an md5 sweep over all 140 images returns zero duplicate groups, so nothing is a re-save of another state |
| `assets/` | `AGENTS-7`, `DATA-AUTH` | مسح الأسرار نضيف: مفيش `apiKey` ولا `secret` ولا `password` ولا `bearer` ولا هيدر private key ولا token ظاهر في `assets/` ولا `web/` ولا في resources الأندرويد<br>The secret scan is clean: no `apiKey`, `secret`, `password`, `bearer`, private key header or token appears in `assets/`, `web/` or the Android resources |
| `assets/native/` | `PERF-15` | العشر master PNGs (416K) مش مضمومين: `pubspec.yaml:86-89` بيسرد `assets/json/azkar/` و`assets/svgs/` و`shorebird.yaml` بس، وده اللي README الـ logo بيقوله<br>The ten master PNGs (416K) are not bundled: `pubspec.yaml:86-89` lists only `assets/json/azkar/`, `assets/svgs/` and `shorebird.yaml`, which is what the logo README states |
| `assets/json/azkar/` | `PROJ-DATA` | قاعدة `{version, items}` envelope بتغطي القوائم المحفوظة اللي `VersionedListStore` بيكتبها؛ ودول assets مقروءة بس مضمومة، وكل الـ 23 ملف مطابقين للـ 23 مفتاح في `categories.json`<br>The `{version, items}` envelope rule covers persisted lists written by `VersionedListStore`; these are read-only bundled assets, and all 23 files match the 23 keys in `categories.json` |
| `assets/native/notification_large_light.png` | `PERF-15` | مطابق بايت لبايت لـ `icon_foreground_light.png` (وزوج الـ dark)، واللي README الـ logo بيسجّله بقصد مع تحذير من إعادة التصدير من غير تأكيد النية<br>Byte-identical to `icon_foreground_light.png` (and the dark pair), which the logo README records deliberately with a warning not to re-export without confirming intent |
| `assets/svgs/logo_light.svg`, `assets/svgs/logo_dark.svg` | `PERF-15` | 32K في الإجمالي ومستخدمين في أي شاشة، بس README الـ logo بيوثّقهم كإنهم محتفظ بيهم لاستخدام جوه الـ app بعدين؛ وده قرار مسجّل، مش drift<br>32K total and currently unused by any screen, but the logo README documents them as kept for future in-app use; that is a recorded decision, not drift |
| `screenshots/qibla/`, `screenshots/quran/`, `screenshots/azkar/` | `DOC-TRUTH` | مصدر الـ capture في الـ READMEs دي (`rebuild/develop @ 78475faa`) متسق مع الملفات: اتضافوا 2026-12-08، نفس يوم الـ commit ده، و`azkar_home_default_light.png` بيعرض الـ home الحالي (مفيش app bar، start card، accent section header)<br>The capture provenance in those READMEs (`rebuild/develop @ 78475faa`) is consistent with the files: they were added on 2026-12-08, the same day as that commit, and `azkar_home_default_light.png` shows the current home (no app bar, start card, accent section header) |

## Notes for the next auditor

- الشريحة دي نضيفة في التسمية والأسرار؛ الفجوة الحقيقية الوحيدة هي تغطية الوثائق، والفريمات الناقصة متسمّية أصلاً في READMEs الـ features.<br>This slice is clean on naming and secrets; the only real gap is documentation coverage, and the outstanding frames are already named in the feature READMEs.
- جرد الـ screenshots القديم عايش في الـ specs، مش في الـ assets: `docs/docs_features.md` DFT-002 وDFT-011 وDFT-018 مسجّلين 198 مسار متسرد ومحدش صوّرهم.<br>The stale screenshot *inventories* live in the specs, not in the assets: `docs/docs_features.md` DFT-002, DFT-011 and DFT-018 record 198 listed paths that were never taken.
- مجموعة الـ salawat هي الأحدث (اتضافت في `375022d3`) وسطر المصدر في README بتاعها بيسّمّي commit أقدم؛ وده doc nit مسجل تحت DFT-008 مش مشكلة assets.<br>The salawat set is the newest (added at `375022d3`) and its README's provenance line names an earlier commit; that is a doc nit recorded under DFT-008 rather than an asset problem.

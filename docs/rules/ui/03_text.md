# Text Rules — `AppStrings`, Wording, Hygiene

**Single source of truth** for every user-facing string. Read it before writing
any Arabic text into a widget.

How text is placed in a layout is in [`01_layout.md`](01_layout.md) §7. Naming
rules are in [`../architecture/01_naming.md`](../architecture/01_naming.md).

---

## 1. The mental model

```
widget  ──►  AppStrings.*          ← the only place Arabic text lives
             core/constants/app_strings.dart
```

- **Arabic is the only language.** There is no translation layer — no ARB, no
  `context.l10n`, no second locale.
- The app was designed in Arabic, so the wording is written directly in Arabic
  and its length defines the layout.
- Strings are `static const` where possible; a `static String` factory method is
  used only when interpolation or a conditional is needed.
- `AppStrings` is organized feature-first (17 sections), then cross-cutting
  groups. Names carry their role suffix (`Error`, `Hint`, `Required`,
  `DialogTitle` / `DialogMessage`, `Step1..4`).
- A general string lives in the first feature that needed it; move it to a
  shared group only when a second feature reads it.
- `AppStrings` is read outside widgets too: failures carry ready Arabic messages
  and widgets render `failure.message`.

---

## 2. 🚨 The rule

> **Every user-facing string lives in `AppStrings`, in Modern Simplified Fusha —
> clear, correct Arabic any speaker understands. No inline text. No dialect.**

```dart
// ✅
Text(AppStrings.prayerTimes)

// ❌ FORBIDDEN
Text('مواقيت الصلاة')            // inline
Text('عايز أعرف مواقيت الصلاة')   // dialect
```

- Punctuation follows the real convention: ASCII `.` ends guidance sentences,
  `؟` appears only in dialog questions, `،` is used sparingly, `«»` wrap quoted
  labels, parentheses are ASCII, and `!` or `…` never appear.
- Prefer a complete, natural phrase over a staccato fragment.
- Error messages are user-friendly and never expose technical details.
- Numbers are Western digits in the UI. Arabic-Indic digits are accepted as
  input and printed back. There is no pluralization: a fixed noun plus the
  number.
- The only Arabic outside `AppStrings` is in `AppValidators`; English is for
  logs, keys, wire values and developer-facing errors.

---

## 3. اختيار الصياغة وتقصيرها

عند إضافة نص جديد أو تعديل نص في `AppStrings`:

- **قارن دائمًا قبل الاعتماد.** حتى لو اقترح المستخدم صياغة بعينها، راجعها داخليًا وقارنها ببدائل أوضح/أقصر، واختر الصياغة الأنسب لأسلوب التطبيق بدل التطبيق الحرفي.
- **طابق أسلوب التطبيق:** فصحى مبسطة واضحة، نبرة هادئة ومباشرة، متسقة مع النصوص الحالية في `AppStrings` (عناوين، أزرار، تأكيد، فارغ، خطأ، نجاح). أعد استخدام نص موجود إن أدى المعنى نفسه.
- **اختر اللفظ الأدق للسياق:** زر = فعل قصير (`حفظ`، `إلغاء`، `متابعة`)، عنوان/رسالة = عبارة كاملة مفهومة، خطأ = ودّي بلا تفاصيل تقنية، تنبيه = واضح بلا حشو.
- **اقصر مع حفظ المعنى.** خفّف الصياغة أولًا قبل اللجوء إلى `maxLines` + `ellipsis`.

| Technique | Before | After |
|---|---|---|
| Drop the polite filler | `من فضلك أدخل بياناتك` | `أدخل بياناتك` |
| One word for a phrase | `الرجاء الانتظار قليلاً` | `جارٍ التنزيل` |
| Drop the pronoun when it is clear | `اضغط هنا لرؤية المزيد` | `تصفح المزيد` |
| Passive → direct | `لم يتم العثور على نتائج` | `لا نتائج` |
| Reuse an existing string | `حفظ التعديلات` | `حفظ` |
| Active → terse | `فشل في حفظ البيانات` | `تعذّر الحفظ` |

- Standard terms with no shorter correct form (proper nouns, brand names,
  numbers, codes) need no shortening.
- If the suggested wording is unclear, dialectal, or longer than needed, propose
  or apply the better alternative while preserving the intended meaning.
- `maxLines` + `TextOverflow.ellipsis` is a safety net, **not** the fix — see
  [`02_widgets.md`](02_widgets.md) §5.

---

## 4. Shape of a string

| Need | Form |
|---|---|
| Fixed text | `static const String name = '...';` |
| Interpolated text | `static String name(String value) => '... $value ...';` |
| Conditional text | `static String name(bool flag) => flag ? '...' : '...';` |

```dart
static const String copiedToClipboard = 'تم النسخ بنجاح';
static String itemCopied(String item) => 'تم نسخ $item بنجاح';
```

- A `static String` factory is the exception, not the default. Use positional
  parameters unless the call site needs named ones (`zikrCopyText` is the only
  named one). Keep interpolation and conditionals inside `AppStrings`, not at
  the caller.
- Multi-line wording uses `\n` inside the string, not a second widget:

```dart
static const String note = '\n\n(تنبيه: يمكنك التعديل لاحقاً...)';
```

---

## 5. Hygiene

- **No aliases.** Never `static const String a = b;`. If a string must be renamed
  or merged, update **every** call site.
- **Reuse before adding.** Prefer an existing string over a near-duplicate; merge
  groups that repeat the same value.
- **No dead strings.** Never add a string that no widget reads — search for
  `AppStrings.<name>` before removing one.
- **Name after meaning**, in camelCase, matching the feature or screen.
  `azkarTasbeehSettingsTitle` currently holds reading-settings text; rename it to
  match its meaning when touched.
- **Group** related strings under a `//` section comment.

---

## 6. Tests

- Assert UI strings through `AppStrings`; literal Arabic is only for fixtures.
- The test tree mirrors `lib`, files carry a topic suffix, and the harness is
  shared.
- Widget harness: `MaterialApp` + `AppTheme.light` + RTL `Directionality` +
  `AppSize.init` + device pixel ratio 1 + `view.reset`, at a fixed surface size,
  plus a 1.5× text-scale stress pass.

---

## 7. Gates

```bash
flutter analyze   # must print: No issues found!
```

### Pre-submit checklist

- [ ] No inline Arabic (or English) text in any widget
- [ ] New text lives in `AppStrings`, in Modern Simplified Fusha (no dialect)
- [ ] الصياغة روجعت/قورنت مع أسلوب `AppStrings` الحالي واختير الأنسب (حتى لو اقتُرحت صياغة محددة)
- [ ] Arabic punctuation follows the convention: ASCII `.`, `؟` only in dialog questions, sparse `،`, `«»` around quoted labels, ASCII parentheses, no `!` or `…`
- [ ] Numbers are Western digits; no pluralization
- [ ] No Arabic outside `AppStrings` except `AppValidators`
- [ ] Error messages are friendly and free of technical detail
- [ ] No alias string
- [ ] No string without a reader
- [ ] Every renamed or merged string is updated at every call site
- [ ] Test tree mirrors `lib`; widget tests use the shared harness and a 1.5× pass

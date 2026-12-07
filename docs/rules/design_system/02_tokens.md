# Tokens & Constants — AppSize, AppDurations, AppConstants, Validators

**Single source of truth** for every number in the app. Read it before
adding a pixel value, a limit or a regex.

Colors, text styles and assets are in [`01_theme.md`](01_theme.md).

| File | Owns |
|---|---|
| `core/constants/app_sizes.dart` | every pixel value in the app |
| `core/constants/app_constants.dart` | everything that is not a pixel or a duration — limits, keys, ratios |
| `core/constants/app_durations.dart` | every `Duration` value in the app |
| `core/utils/app_validators.dart` | input rules: lengths, regexes and error messages |
| `core/utils/context_extension.dart` | `BuildContext` sugar |

---

## 1. 🚨 The one rule that matters most

> **Never write a number in a widget. Every pixel is `AppSize.*`, every
> duration is `AppDurations.*`, and every other threshold is `AppConstants.*`.**

```dart
// ✅
height: AppSize.h48
maxLines: AppConstants.maxTwoLines

// ❌ FORBIDDEN
height: 48
maxLines: 2
```

---

## 2. `AppSize` — pixels only

### Hard rules

```dart
// ✅ every family is SCALED to the device
AppSize.p16   AppSize.h48   AppSize.w24   AppSize.r16   AppSize.f16   AppSize.icon24

// ❌ FORBIDDEN
EdgeInsets.all(16)
SizedBox(height: 48)
BorderRadius.circular(16)
TextStyle(fontSize: 16)
```

- **Only pixels live here.** A percentage, a ratio or an opacity is **not** a
  size — it goes in `AppConstants`; a duration goes in `AppDurations`.
- Tap-target and single-line field heights use
  `max(AppSize.h48, AppConstants.minTapTarget)`; `AppSize.h48` alone falls below
  48 on small screens. `AppPressable` enforces the same floor for arbitrary
  children.
- `canExpand: true` requires `minHeight` from `AppSize.*`, otherwise the field has
  unbounded height inside a `mainAxisSize.min` column.
- `AppSize` values are **getters, not constants** (they scale with
  `_shortestSide`). Two consequences:
  - They **cannot** be used as a `const` default or inside a `const` widget. Make
    the parameter nullable and resolve it in `build()`:
    ```dart
    // ✅
    final double? strokeWidth;
    ... BorderSide(width: strokeWidth ?? AppSize.borderWidth)
    ```
  - Never compute a token once and cache the result.
- `AppSize.init(context)` runs in `SanaApp`'s `MaterialApp.builder` on every
  build so the scale follows the current screen metrics. Reading any token
  before the first build is a `LateInitializationError`.
- Only **unscaled** metrics are const-safe: `contentMaxWidth`, `tooltipRadius`
  and the `bp*` breakpoints.
- Portrait is locked, so the shortest side is always the width and the
  breakpoints are width classes.
- `_scaled` clamps into the **0.8× … 1.3×** band and swaps the bounds for
  negative values, so a negative token keeps its magnitude inside the band.
- `AppSize` is presentation-only: domain and data layers never import it.

### The scale families — full inventory

Every value is **scaled** by `_shortestSide / 375` and clamped into a
**0.8× … 1.3×** band, so a token can never collapse or explode on an extreme
device.

| Family | Tokens | Feeds |
|---|---|---|
| Icon / element sizes | `icon10` `icon16` `icon20` `icon24` `icon32` `icon40` `icon48` `icon88` | icon and element dimensions |
| Padding | `p2` `p4` `p6` `p8` `p12` `p16` `p20` `p24` `p32` `p48` `p64` | the most-used family — **`AppGap` and every `EdgeInsets`** |
| Font sizes | `f10` `f11` `f12` `f13` `f14` `f16` `f20` `f24` `f32` `f48` | `AppTextStyles` only — never `TextStyle(fontSize:)` |
| Heights | `h10` `h12` `h18` `h30` `h40` `h44` `h48` `h52` `h56` `h64` `h75` `h88` `h135` `h150` `h200` | widget dimensions — `height:`, `minHeight:` |
| Widths | `w4` `w8` `w24` `w40` `w48` `w52` `w72` `w88` `w140` | widget dimensions — `width:`, `minWidth:` |
| Radii | `r4` `r5` `r6` `r8` `r12` `r16` `r18` `r24` `r26` + `circularRadius` (= 99, fully rounds) | `BorderRadius.circular(AppSize.r16)` |

The file keeps this order: Icons → Padding → Screen padding → Fonts →
Heights → Widths → Radii → Borders → Reorder → Layout → Overlay → Qibla; every
family is ascending.

### Composite padding tokens

| Token | Value | Use |
|---|---|---|
| `AppSize.shp` | `EdgeInsets.symmetric(horizontal: p16)` | the screen's horizontal padding |
| `AppSize.stp` | `p16` | the top padding above a screen's content |
| `AppSize.sbp` | `p12` | the fixed bottom inset of a screen |

`AppSize.keyboardHeight(context)` reads the keyboard inset — use it instead of
`MediaQuery.viewInsetsOf` in a widget. `AppSize.appBarInset(context)` returns the
pinned app bar height (toolbar + status bar) — use it instead of assembling
`kToolbarHeight` and `MediaQuery.paddingOf` in a widget.

Context-aware metrics are functions: `keyboardHeight`, `appBarInset`,
`maxSheetHeight`, `maxSheetBodyHeight`, `textBlockMinHeight`. Composite metrics
may derive from other tokens (`compassRadius = compassDiameter / 2`).

### Screen edge vs surface padding

Padding is classified by **what it touches**, never by its value:

| Padding sits | Token | Example |
|---|---|---|
| Between content and the screen edge (the gutter) | `shp` sides · `stp` top · fixed `sbp` bottom inset; fixed azkar/tasbeeh counter readers use `p32`; Quran reader owns its full-screen layout | `SliverPadding(padding: AppSize.shp)` · `Scaffold(bottomNavigationBar: AppScreenBottomInset())` |
| Inside a surface — card, sheet, tile, field, dialog | `p*` | `EdgeInsets.all(AppSize.p16)` inside `AppSectionCard` |

- A raw `p16` on the screen edge is a bug even when the value matches today: it
  stops following `shp` the moment the standard gutter changes.
- The gutter idiom is `shp.copyWith(top: stp)`; `stp` is only for the top of a
  top-level screen (below a pinned app bar the top is `p8`).
- `shp` and `stp` go into screen-content `padding:`; `sbp` is reserved for the
  fixed `Scaffold.bottomNavigationBar` inset, not a trailing list spacer. See
  [`../ui/01_layout.md`](../ui/01_layout.md).
- One bottom-inset path: `AppScreenBottomInset` in `bottomNavigationBar`; `p32`
  only for the azkar/tasbeeh counter readers; `sbp` inside a sheet.
- Inside a surface the value is chosen per design and stays a plain `p*`: a card
  is not the screen, so a field's inner padding must never become `shp`.
- Known intentional exceptions: `SettingsView` relies on each tile's own `p16`
  gutter instead of `shp` on the list; `AppStateView` (empty/error states) uses
  `p24`/`p48` inside a centered surface; `AppDialog` uses a `p24` inset because a
  dialog is an inset surface, not a screen.

### Component metrics — role-named, not value-named

```
Borders    borderWidth (1) · dividerThickness (1)
Strokes    progressStrokeWidth (4) · progressStrokeWidthLarge (8)
Reorder    reorderScrollThreshold (80)
Layout     contentMaxWidth (640, unscaled)
Overlay    tooltipRadius (8, unscaled — used by AppTheme before AppSize.init)
```

These carry no number in their name, because the number would mean nothing alone.

### Breakpoints

```dart
static const double bpMobile = 600;
static const double bpTablet = 900;
static const double bpDesktop = 1200;
```

`context.sizeClass` reads them and returns `compact` / `medium` / `expanded` /
`large`.

### 🚨 `AppGap` takes `p*` tokens

```dart
// ✅ CORRECT
AppGap.h(AppSize.p16)   // vertical gap
AppGap.w(AppSize.p8)    // horizontal gap

// ❌ FORBIDDEN
SizedBox(height: 16)
SizedBox(width: 8)
AppGap.h(AppSize.h48)     // a height token in a gap
AppGap.w(AppSize.icon24)  // an icon token in a gap
```

**Memory rule:** `Gap = p*`. `Dimension = h*` / `w*`. Never swap. `.h` is
vertical and `.w` is horizontal — the suffix names the `SizedBox` dimension,
not the axis. The only exception is a computed spacing value or `sbp`
(`AppGap.w(_gap)` in the marquee, `AppScreenBottomInset`) — never `h*`, `w*`,
icon or font.

A `SizedBox` that **constrains a child** is correct and stays — it is not
spacing.

`AppDivider` is a hairline with no vertical padding. Add spacing with
`AppGap.h(AppSize.p*)` outside it; never enlarge `Divider.height` to make room.

### Naming

- Scale families are **value-named** (`p16`, `h48`, `f24`, `icon24`, `r8`): the
  number *is* the value.
- Component metrics are **role-named** (`borderWidth`, `contentMaxWidth`): the
  number would mean nothing on its own.
- Never mix the two styles inside a group, and never repeat the value in a role
  name.

Common roles: `p16` gutter/card · `p12` sheet/control · `p8` dense · `p4` micro ·
`h48` row · `h56` ring/FAB · `h64` toolbar · `h75` field · `h88` gauge/menu ·
`h135` bead · `h200` big ring · `w48` square target · `w52` toolbar · `w88` slot ·
`w140` menu · `r16` surface · `r12` control · `r8` small · `r4` badge ·
`r24` sheet top · `circularRadius` pill · `f14` body · `f12` caption ·
`f11` tiny label.

### Usage conventions

- Match the family to the role: icon dimensions use `icon*`, radii `r*`,
  heights `h*`; never a padding token as an icon size or a radius. Squares may
  use `h*` or `w*` interchangeably.
- A token reused in a build is read into a named local.
- Arithmetic on tokens is allowed; a raw multiplier must be a named constant
  (`AppSize.f11 * AppConstants.scaleSwitch`).
- No speculative or dead tokens: a token with no use is deleted, and it is added
  back with the screen that needs it.

### Adding a size

1. Look for an existing token with that value first — `p16` already covers 16.
2. If nothing fits, add it to the family, in ascending order.
3. **Don't add speculative tokens** — add the token when the screen that needs
   it exists.

---

## 3. `AppConstants` — everything that isn't a pixel

- **No pixels or durations here** (§1). A corner radius, height or padding is
  `AppSize`; a duration is `AppDurations` as a value token (`ms200`, `s2`),
  never named after its use case. Unscaled animation travel, painter geometry
  and accessibility floors stay here because they are not design sizes.
- Purpose-named values are used in exactly one place: `marqueeSpeedPxPerSecond`.
- A default that belongs to an entity lives on the entity (e.g.
  `AzkarTasbeehSettingsEntity.defaultFontSize`), not in `AppConstants`.
- **Never put API data here** — no URLs, ids or names. If the backend will send
  it, it is not a constant.
- Groups are feature-first, not sorted by value; semantic ladders live together
  (`opacity*`, `scale*`, `progress*`). `progressStart` / `progressComplete` are
  the universal 0/1 aliases chosen by domain.
- Per-feature constants may live in the feature (`azkar_reminder_constants`,
  `notification_budget`, entity bounds). Key namespaces: `AppStorageKeys`
  (snake_case, `local_storage`), `AppMapKeys` (camelCase, `constants`), and
  feature JSON keys in the feature's constants.
- Physical or sensor constants keep the value and unit in the name
  (`qiblaLocationDistanceFilter10m`, `qiblaMagStrengthMin15uT`,
  `earthRadiusKm`); persisted enum-like strings live in `AppConstants`.
- `AppConstants`, `AppDurations`, `AppMapKeys` and `AppStorageKeys` are
  Flutter-free holder classes (`X._()` in core, `abstract final class` in
  features).

### Adding a constant

1. Confirm it isn't a pixel (→ `AppSize`) or API data (→ the feature).
2. Add it to the right group and keep the group ordered.
3. Reuse an existing constant instead of adding a near-duplicate.

---

## 4. `AppValidators` — input rules in one place

- All input rules live here, so a rule can never be enforced in one place and
  forgotten in another.
- Error messages come from `AppStrings` — never a literal string in a widget.
- **Every new field must use `AppValidators`: required + `arabicLetters`/`minLetters` for text and a `max` for counts — a one-character or punctuation-only value is never valid. Validate again before saving (cubit/use case) and sanitize when reading storage.**
- A validator returns `String?` (the message) or `null`:

```dart
// ✅
validator: validateFeedbackIssue,

// ❌ NEVER
validator: (v) => v!.trim().isEmpty ? 'required' : null,
```

- Structure: private regexes → formatter getters → validators → private
  formatters.
- Messages are injected by the caller; the file never imports `AppStrings`.
- Optional validators return `null` on empty, so callers chain
  `requiredField(...) ?? ...`.
- Enforcement is three layers: the form gate, a re-parse on save, and cubit
  re-validation; reads sanitize stored values. Digit normalization is shared,
  and `targetCountMaxDigits` ↔ `tasbeehMaxCount` is pinned by a test.

---

## 5. `ContextExtensions` — `BuildContext` sugar

| Member | Use for |
|---|---|
| `context.color` | every theme color |
| `context.systemUiOverlay(child)` | match the system navigation bar with the theme — used once in `SanaApp` |
| `context.unfocus()` | dismiss the keyboard on submit and on a tap outside a field |
| `context.popOnce()` | pop only while the route is still top-most (guards double taps) |
| `context.preventTextScaling(child)` | pin text scale at 1 — applied once in `SanaApp`, never in a screen |
| `context.shouldReduceMotion` | skip animations when the user asked for less motion |
| `context.sizeClass` | width-class layout decisions |
| `context.isDark` | **not for widgets** — read `context.color.*` and let the theme decide |

- The file also owns `AppSizeClass`; `isDark` is used internally by
  `systemUiOverlay`; `sizeClass` is currently not consumed anywhere.
- RTL: use directional variants for asymmetric geometry
  (`EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`);
  numeric rows force `TextDirection.ltr`; input text forces RTL.
- Reduce motion: either `Duration.zero` or jump the controller to its end;
  tests inject `MediaQuery(disableAnimations: true)`.

---

## 6. Gates

```bash
flutter analyze   # must print: No issues found!
```

Pre-submit checklist:

- [ ] No raw number in a widget — `AppSize.*` for pixels, `AppDurations.*` for durations, `AppConstants.*` otherwise
- [ ] Screen-edge padding uses `shp` / `stp`; fixed screen-bottom spacing uses
      `AppScreenBottomInset` (`sbp`), except azkar/tasbeeh readers (`p32`)
- [ ] No `const` default or `const` widget uses an `AppSize` token
- [ ] Every `AppGap.h()` / `AppGap.w()` takes a `p*` token — never `h*`, `w*`, icon or font
- [ ] Empty spacing is `AppGap`, not `SizedBox`
- [ ] No new token without checking for an existing one with that value
- [ ] No dead or speculative token
- [ ] Families match the role (icon size → `icon*`, radius → `r*`)
- [ ] Any raw multiplier is a named `AppConstants` value
- [ ] Feature constants stay in the feature; keys live in their namespace
- [ ] No API data in `app_constants.dart`
- [ ] Validator messages come from `AppStrings`, not a literal
- [ ] No `context.isDark` in a widget — use `context.color.*`

---

## 7. Tests

- Harness: fixed surface (400×900 default), DPR 1, `tester.view.reset`,
  `AppSize.init` inside a builder, then `pumpAndSettle` (or `settle: false` for
  infinite animations).
- Assertions: defaults against `AppSize.*`, explicit overrides against the
  literal values, `closeTo` for measured layout; text-scale stress is 1.5;
  there is no `pump(AppDurations.*)`.
- No goldens; no tests around the scale band or the breakpoints yet.

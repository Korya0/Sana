# Design Theme — Colors, Typography, Icons & Assets

**Single source of truth.** Read this file before adding or changing any color, text style, icon, or asset.

- Colors: `core/theme/colors/` · `core/theme/extensions/app_colors.dart`
- Typography: `core/theme/fonts/`
- Icons: `core/theme/icons/app_icons.dart`
- Assets: `core/constants/app_assets.dart` · `core/theme/extensions/assets_extension.dart`
- Sizes and spacing: [`02_tokens.md`](02_tokens.md)

## 1. Core Rules

- Reuse existing tokens before creating new ones.
- Theme-dependent values must be accessed through `context.color.*` or `context.image.*`.
- Overlay surfaces (bottom sheets, dialogs, toasts) must resolve `context.color.*` inside the overlay builder, never capture a `Color` before calling `show...`; a captured color keeps the old theme while the overlay stays open.
- Theme-independent colors belong in `AppColorsCommon`.
- Never branch on brightness inside widgets. `context.isDark` is only for adapting a third-party package API that demands a brightness (e.g. `quran_library` styles) or inside a context-less service; a widget never uses it to choose app colors.
- Never use raw `Color(...)`, `Colors.*`, hex values, or asset paths in UI code.
- Keep light and dark palettes synchronized.
- Every color token carries a usage comment (see §8).
- Never change approved color values without explicit approval.

```dart
// Correct
color: context.color.textPrimary;
color: AppColorsCommon.white;

// Forbidden
color: Color(0xFFD4AF37);
color: context.isDark ? AppColorsDark.primary : AppColorsLight.primary;
```

## 2. Color Naming & Usage

### Brand colors

- `primary`: Primary brand color for the current theme.
- `secondary`: Secondary brand color for the current theme.

**Important:** `secondary` is a brand color, not the secondary text or icon color.

### Required tokens

| Group | Tokens | Usage |
|---|---|---|
| Backgrounds | `scaffoldBackgroundColor`, `secondaryScaffoldBackgroundColor` | Screen and surface backgrounds |
| Brand | `primary`, `secondary` | Brand colors |
| Text | `textPrimary`, `textSecondary`, `textDisabled`, `errorText`, `textBrand`, `textBrandSecondary` | Text roles |
| Icons | `iconNeutral`, `iconPrimary`, `iconSecondary`, `iconDisabled`, `iconBrand`, `iconBrandSecondary` | Icon roles — `iconNeutral` is the default in chrome |
| Surfaces | `surfaceBrand`, `surfaceBrandSecondary`, `surfaceSelected`, `surfaceDisabled` | Surface roles |
| Borders | `borderBrand`, `dividerColor`, `trackColor` | Borders, dividers and progress tracks |
| Actions | `actionPrimary`, `actionSecondary` | Interactive backgrounds |
| Foreground on actions | `textOnPrimary`, `iconOnPrimary`, `textOnSecondary` | Foreground on those backgrounds |

Do not add `textTertiary`, `iconTertiary`, `textAccent`, `textInverse`, or `iconInverse` unless explicitly required.

### Color usage rules

- `textPrimary`: Main readable text.
- `textSecondary`: Supporting text, regardless of the brand's secondary color.
- `textDisabled`: Text for disabled elements.
- `errorText`: Error messages and destructive labels on card surfaces; it is also the color of destructive icons — there is no `iconError` token.
- `AppColorsCommon.errorColor` with `AppColorsCommon.white`: Filled destructive actions when an error-colored action surface is needed.
- `textBrand`: Text using `primary`.
- `textBrandSecondary`: Text using `secondary`.
- `iconNeutral`: Default icon color in chrome (app bars, sheets, options) — black in light, white in dark.
- `iconPrimary`: Brand-forward icon color; green in light and gold in dark. It is not the neutral default.
- `iconSecondary`: Supporting icon color.
- `iconDisabled`: Icons for disabled elements.
- `iconBrand`: Icons using `primary`.
- `iconBrandSecondary`: Icons using `secondary`.
- `surfaceBrand` / `surfaceBrandSecondary`: Use only when a surface intentionally needs a brand background.
- `surfaceSelected` / `surfaceDisabled`: Selected and disabled backgrounds.
- `borderBrand`: Borders for highlighted brand elements.
- `dividerColor`: Neutral separators, and the neutral border/track/base for cards, chips, fields, skeletons, and handles.
- `trackColor`: Empty progress tracks and gauges.
- `actionPrimary` / `actionSecondary`: Primary and secondary action backgrounds.
- `textOnPrimary` / `textOnSecondary`: Text colors chosen for sufficient contrast on the corresponding action backgrounds.
- `iconOnPrimary`: Icon color chosen for sufficient contrast on `actionPrimary` and `surfaceBrand`.

### Palette conventions

- **Dark lift:** in the dark palette, edge tokens are deliberately lighter than their base (`borderBrand` is lighter than `primary`, `trackColor` lighter than `dividerColor`); in light they alias the base. Keep this when adding an edge token.
- **On-colors are asymmetric:** `textOnSecondary` stays white in both themes; `textOnPrimary` / `iconOnPrimary` flip to black in dark. There is no `iconOnSecondary`.
- `surfaceSelected` is a brand-hue tint; `surfaceDisabled` is neutral.
- **Error roles are split:** `errorText` is theme-aware and feeds text, icons and `ColorScheme.error`; `AppColorsCommon.errorColor` is fixed and feeds error borders, filled destructive actions and `errorContainer`.
- Feedback colors are theme-independent even when they equal one theme's brand; `warningColor` / `infoColor` are currently unused, so check before relying on them.
- **Brand identity flips between themes:** light `primary` / `secondary` are two greens; dark `primary` is gold while `secondary` stays green. `secondary` always pairs with white text.
- `primary` accents content (switches, sliders, progress, accent bars); `actionPrimary` is for filled actions; `surfaceBrand` is for intentionally brand-backed surfaces.
- Opacity is always `withValues(alpha:)` with an `AppConstants.opacity*` value — never an alpha token or a raw alpha literal.
- Painters receive already-resolved colors (no `BuildContext`); reusable widgets may expose `Color?` escape hatches that default to tokens.
- Shadows are rare, fixed black, and theme-independent; everything else uses `AppConstants.elevationNone`.

**Contrast:** Always verify text and icon contrast against the actual background. If an approved color has insufficient contrast, report the issue and propose an alternative; do not silently change the palette.

## 3. Theme Architecture

```text
AppColorsCommon  → Shared colors, identical in both themes
AppColorsLight      → Light palette
AppColorsDark       → Dark palette
AppColors         → Theme-aware color extension
context.color.*  → Widget access

AppAssets        → Shared asset paths (core/constants/app_assets.dart)
context.image.*  → Theme-aware asset paths (core/theme/extensions/assets_extension.dart)
```

When adding a theme-dependent color, update both palettes and every required `AppColors` location: constructor, field, `copyWith`, `lerp`, `AppColors.light`, and `AppColors.dark`.

- `AppColors` is a hand-written `ThemeExtension`: `copyWith` returns `AppColors`, and `lerp` uses `Color.lerp(...)!` guarded by `if (other is! AppColors) return this;`.
- Palette classes are static-only (`AppColorsLight._()`), one file per palette, with tokens ordered by role.
- All raw `Color(0x...)` literals are quarantined in the three palette files; `Colors.*` never appears in `lib/`.

Use identical token names in both palettes. Never duplicate common colors in the light and dark palettes.

### Material mapping conventions

`AppTheme` maps Material 3 slots explicitly so framework defaults (for example the default purple) never leak into the UI:

- `ColorScheme`: `tertiary = secondary`; `outline = outlineVariant = dividerColor`; `inversePrimary` is the opposite palette's `primary`; `surfaceTint = primary`; `shadow = scrim = black`; `error = errorText` while `errorContainer = AppColorsCommon.errorColor`; `surfaceContainer*` mapping is intentionally asymmetric between light and dark.
- Surfaces: sheets, dialogs, dropdowns and the nav bar use `secondaryScaffoldBackgroundColor`; the app bar and sheet-body inset use `scaffoldBackgroundColor`; a sheet route is transparent and resolves its surface inside the builder.
- Interaction feedback is owned by `AppPressable`: the theme sets `NoSplash` with transparent splash/highlight/hover; tooltips are brand-filled (`primary` background, `textOnPrimary` text).
- `ThemeMode` plumbing: the mode strings live in `AppConstants`, the storage key in `AppStorageKeys`, and the default is `ThemeMode.system`.

## 4. Approved Color Values

### Light

```dart
static const Color scaffoldBackgroundColor = Color(0xFFF5F6F8);
static const Color secondaryScaffoldBackgroundColor = Color(0xFFFFFFFF);

static const Color primary = Color(0xFF2E7D32);
static const Color secondary = Color(0xFF246B3B);

static const Color textSecondary = Color(0xFF667085);
static const Color errorText = Color(0xFFD32F2F);
```

### Dark

```dart
static const Color scaffoldBackgroundColor = Color(0xFF000000);
static const Color secondaryScaffoldBackgroundColor = Color(0xFF1C1C1E);

static const Color primary = Color(0xFFD4AF37);
static const Color secondary = Color(0xFF18624B);

static const Color textSecondary = Color(0xFF9CA3AF);
static const Color errorText = Color(0xFFEF5350);
```

Tokens that mirror `primary` (`iconPrimary`, `textBrand`, `iconBrand`, `surfaceBrand`, `actionPrimary`) always carry the same value as `primary` in that palette; `iconSecondary` mirrors `textSecondary` and `iconOnPrimary` mirrors `textOnPrimary`.

`borderBrand` and `trackColor` are deliberately not mirrors in dark: they are lifted for visibility (`borderBrand #E6C85A`, `trackColor #4C5157`).

These values are approved. Keep them unchanged unless explicitly instructed otherwise.

### Common colors

`AppColorsCommon` contains only colors intentionally shared between themes, including:

- `transparent`
- `black`
- `white`
- `successColor`
- `warningColor`
- `errorColor`
- `infoColor`

Define each shared value once. Do not duplicate it in `AppColorsLight` and `AppColorsDark`.

## 5. Typography — AppTextStyles

- File location: `core/theme/fonts/`
- Cairo is the default UI font. It ships as **one variable file** —
  `assets/fonts/cairo/Cairo-VariableFont_slnt,wght.ttf`, `wght` axis `200–900` —
  declared once in `pubspec.yaml` without a `weight:` field. Flutter maps
  `TextStyle.fontWeight` to the `wght` axis, so per-weight font files and manual
  `fontVariations` are not used.
- Amiri Quran is a static font (`w400`) used for Quran text.
- Font families and supported weights must be centralized in
  `app_fonts_family.dart`: `CairoFontWeight.w200` … `w900`, and
  `AmiriQuranFontWeight.w400`.
- Font family keys are lowerCamelCase and equal the pubspec family string
  (`cairo = 'Cairo'`); font folders are snake_case.
- Use `AppSize.f*` for font sizes and the relevant family weight enum for font weights.
- Reuse existing text styles before creating new ones.
- No inline `TextStyle`, raw `fontFamily`, or `.copyWith` on styles in UI code.
- Every style is a static method taking `BuildContext`; the color-role suffix
  vocabulary maps 1:1 to the `AppColors` text tokens: `Primary`, `Brand`,
  `Error`, `Secondary`, `OnPrimary`, `BrandSecondary`, `White`, `Disabled`.
- Naming extensions: `fontQuran...` marks the Quran family;
  `fontZikrW700Primary(context, size)` is the only size-parameterized style
  (user-scalable reading text); a context variant appends a role suffix
  (`...Category`). Line height is opt-in via `AppConstants.lineHeight*`.
- `_app` is `const TextStyle(fontFamily: Cairo)`; `_quran` is `static final`
  with the Amiri family and `w400`. The catalog only uses
  `CairoFontWeight.w500` / `w700` / `w800` (plus Amiri `w400`) even though the
  enum declares `w200`–`w900`.
- Global typography comes from `ThemeData.fontFamily`, never a `textTheme` override.
- `AppTextStyles.withOverrides` is the sanctioned `copyWith` escape hatch;
  direct `.copyWith` on an app style in UI code is forbidden.
- Reading text is user-scalable with entity-owned bounds (min/max/default
  clamped), and numeric or Latin runs are forced LTR inside the RTL layout.
- Every style derives from the appropriate private base (`_app` or `_quran`) and uses semantic theme colors when its color varies by theme; the style name accurately describes its actual color role.

Naming pattern:

```text
font{Size}W{Weight}{ColorRole}
```

Examples: `font12W500Secondary`, `font14W700White`, `fontQuran24W400Primary`.

## 6. Icons — AppIcons

- File: `core/theme/icons/app_icons.dart`
- Use `AppIcons.*`; never use raw `Icons.*` in widgets.
- Name icons by concept, not glyph appearance.
- One concept must have one canonical icon; do not duplicate icons for different colors or sizes. Distinct concepts may share a glyph (navigation `home` vs the home category `house`) — the rule forbids duplicates for the same concept, not distinct concepts that happen to share a glyph.
- Use `AppSize.icon*` for sizes and `context.color.icon*` for colors.
- Brand marks and logos belong in assets, not the icon inventory.
- `AppIcons` is a flat class of `const IconData` grouped by section comments; every token is `const` so icon tree-shaking works.
- Source mix: `SolarIconsBold` by default, `FlutterIslamicIcons` for Islamic symbols, Material `Icons` only when clearly best; `SolarIconsOutline` only for edit/copy.
- RTL: `back` and `arrowForward` are deliberately swapped; play-like icons are mirrored with `Transform.flip`.
- Icons are consumed as data too (bottom-nav config, enum→icon mapping with a fallback).
- Raw `Icons.*` exists only inside `AppIcons` and test stubs.
- Package icon widgets (`QuranLibraryIcon`) may coexist with `AppIcons`; a widget may accept `IconData?` or `Widget?` for them.

### Choosing an icon (before adding or changing one)

- **Always compare before choosing.** Even when a specific icon was requested, compare it internally against the project's available packages (`solar_icons_flutter` — `SolarIconsBold` for the primary style, `flutter_islamic_icons` for Islamic symbols, and Material `Icons` when needed) and pick the best fit for the meaning and the app's visual style.
- **Consistency first:** prefer `SolarIconsBold` for general UI elements, and `FlutterIslamicIcons` when the Islamic symbol is clearer for the meaning. Use Material only when there is no suitable alternative or it is clearly better in context.
- **Check the context:** where it is used (tab, action button, empty/error state, azkar section...), how clear the meaning is, and its RTL compatibility, size and color via `AppSize.icon*` and `context.color.icon*`.
- **Reuse:** if an `AppIcons` token already expresses the concept, use it instead of creating a duplicate. Add a new token only for a new concept, with a semantic name (the concept, not the glyph).
- **Do not apply blindly:** if the requested icon is a poor fit, suggest the better alternative with a short reason (or adopt it with an explanation) instead of applying it unreviewed. The goal is the best icon for the app's system, not literal execution.

## 7. Assets

- Shared assets: `AppAssets.*` in `core/constants/app_assets.dart`.
- Use existing constants; never hardcode asset paths in widgets.
- Real tree: only `assets/svgs/`, `assets/json/` and `assets/fonts/` ship;
  `assets/native/` holds design masters that never ship. SVG is the only
  bundled image format, and `flutter_svg` is used by `quran_library` only.
- `AppAssets` is a flat class with a private constructor and section comments;
  members are lowerCamelCase; file names are snake_case with `_light` / `_dark`
  suffixes; dynamic paths are static functions whose doc comment ties the key
  to the file name.

## 8. Required Comments

Every color declaration must have a short comment immediately above it describing its intended use.

```dart
// Screen background.
static const Color scaffoldBackgroundColor = Color(0xFFF5F6F8);

// Main readable text.
static const Color textPrimary = Color(0xFF000000);

// Supporting text. Verify contrast on the target background.
static const Color textSecondary = Color(0xFF667085);

// Brand-colored icon.
static const Color iconBrand = Color(0xFF2E7D32);
```

Comments must describe actual usage, not merely repeat the variable name. Add a warning only when a token is easy to misuse or requires a contrast check. Keep comments concise and in English. Group comments in `AppColors` are acceptable because every value is commented in the palettes.

## 9. Final Checks

Before completing theme changes:

- [ ] Existing tokens were reused wherever possible.
- [ ] New icons/assets were compared against existing project options and fit the app style and concept (even when a specific choice was requested).
- [ ] Every color declaration has a useful usage comment.
- [ ] Light and dark palettes contain matching semantic tokens.
- [ ] Shared colors exist only in `AppColorsCommon`.
- [ ] Theme-dependent values are accessed through `context.color.*`.
- [ ] No raw colors, inline text styles, raw icon glyphs, or asset paths exist in UI code.
- [ ] Font weights read as `<Family>FontWeight.w*.weight`; Cairo stays one variable file.
- [ ] Text and icon contrast was checked.
- [ ] All theme extension fields and configurations are synchronized.
- [ ] `flutter analyze` passes with no issues.

## 10. Tests

- Widget harnesses pump `AppTheme.light`; dark theme only in tests that are about dark.
- Color assertions use the palette constants for surfaces and `tester.element` for token colors; raw `Colors.*` is allowed only as a sentinel in painter unit tests.
- Icons are pinned by `AppIcons` tokens and text by `AppStrings`; text styles are almost never asserted.
- There are no inventory tests for `AppTextStyles`, `AppIcons` or `AppAssets` — the final checklist is manual.

**Final rule:** Inspect this document and the existing implementation before introducing anything new. Prefer clear semantic names, concise comments, and the smallest change that satisfies the requirement.

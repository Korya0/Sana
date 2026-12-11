# Violations — core: theme and constants

Phase 1 (rules audit). Base commit `375022d33446b48446f8790e369be9b108782761`, branch `final/refactor`.

Scope: `lib/core/theme/**`, `lib/core/constants/**`, and their tests `test/core/theme/**`, `test/core/constants/**`. Every file in scope was read in full; `packages/` is out of scope. No code was changed.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 13 |
| nit | 9 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| THM-001 | `lib/core/theme/app_theme.dart:29` and `:85` | `UI-3` | minor | Both `ColorScheme` literals leave `surfaceDim` and `surfaceBright` unmapped, so the framework defaults leak into those two slots. Every other M3 slot is mapped. | Map both slots in light and dark (or record a deliberate omission in `docs/decisions.md`). |
| THM-002 | `lib/core/theme/colors/colors_light.dart:12` | `UI-10` | minor | `textBrand`, `iconBrand`, `surfaceBrand`, `borderBrand` and `actionPrimary` all repeat the `primary` literal `0xFF2E7D32`; in `colors_dark.dart:12` four of them (`textBrand`, `iconBrand`, `surfaceBrand`, `actionPrimary`) repeat `primary` again. A token was added per role instead of reusing one. | Collapse the duplicates onto `primary`, or state why each role needs its own name in `docs/decisions.md`. |
| THM-003 | `lib/core/theme/app_theme.dart:27` | `UI-TEXT` | nit | The tooltip text style is an inline `const TextStyle(color: …)`, so it gets no family, size or line height from `AppTextStyles`. | Add a tooltip style to `AppTextStyles` and use it in both themes. |
| THM-004 | `lib/core/theme/app_theme.dart:12-122` | `STYLE-ORG` | minor | `light` and `dark` are two 55-line copies that differ only in the palette class they read; every slot is written twice. | Build both from one function that takes an `AppColors` palette. |
| THM-005 | `lib/core/constants/app_sizes.dart:160` | `UI-14` | minor | `tooltipRadius` is a role-named metric inside the value-named size family, and it repeats the value of `r8` in the same class. | Use `r8` where init has run, or move the const to a component-metrics group. |
| THM-006 | `lib/core/constants/app_sizes.dart:29-30` | `UI-14` | nit | `maxSheetBodyHeight` subtracts the dimension token `h150` as if it were the sheet's chrome height, so an unnamed component metric is expressed as a size token. | Name the ceiling offset (`sheetChromeHeight`) or derive it from the real header. |
| THM-007 | `lib/core/constants/app_sizes.dart:35-46` | `STYLE-ORG` | nit | `textBlockMinHeight` does layout arithmetic (`p16` plus `borderWidth` times 2 as block chrome) inside the token holder. | Move it to a layout helper, or name the block chrome it adds. |
| THM-008 | `lib/core/constants/app_sizes.dart:102` | `STYLE-ORG` | minor | `f32` has no reader in `lib/` or `test/`. Dead token. | Delete it. |
| THM-009 | `lib/core/theme/colors/app_colors_common.dart:19` and `:25` | `STYLE-ORG` | minor | `warningColor` and `infoColor` have no reader; only `successColor` and `errorColor` are used. Dead tokens. | Delete both, or use them in the feedback surfaces they were added for. |
| THM-010 | `lib/core/constants/app_constants.dart:15-17`, `:24-50`, `:93`, `:103`, `:105-117` | `ARCH-FOLD` | minor | Feature tuning lives in `core/constants`, which the fixed structure reserves for app-wide assets, durations, keys, sizes and storage keys: `azkarCategorySkeletonCount`…`tasbeehChipIntervalSpan`, `qiblaFacingTolerance`…`qiblaHelpRotateCycles`, and the same pattern at `:15-17` (`zikrTextMaxLength`, `zikrVirtueMaxLength`, `targetCountMaxDigits`), `:93` (`counterCompactLimit`) and `:103` (`locationDistanceFilter10m`). | Move each feature block to its feature constants file; keep `AppConstants` for cross-cutting values. |
| THM-011 | `lib/core/constants/app_strings.dart:329` | `PROJ-COPY` | minor | `salawatRepeatMinuteUnit` has no reader in `lib/` or `test/`; the interval strings build their own «دقيقة». Dead string. | Delete it. |
| THM-012 | `lib/core/constants/app_strings.dart:32` vs `:41` | `PROJ-COPY` | nit | One control is named twice: the toggle strings say «التمرير» and the help step says «التمرير التلقائي» for the same feature. | Pick one term and use it in both strings. |
| THM-013 | `lib/core/theme/extensions/assets_extension.dart:4-16` | `STYLE-NAME` | minor | One file holds two public declarations (the `AppImages` class and the `AssetsExtension`), so the file name does not match its class; and nothing in `lib/` reads `context.image`, so the whole file is dead. | Delete the file and its two tests, or fold `logo` into the asset tokens with a single declaration. |
| THM-014 | `lib/core/theme/fonts/app_fonts_family.dart:10-31` | `STYLE-NAME` | nit | `CairoFontWeight` and `AmiriQuranFontWeight` re-wrap `FontWeight` with no added meaning, and `AmiriQuranFontWeight` has a single value. | Use `FontWeight` directly in `AppTextStyles`. |
| THM-015 | `lib/core/theme/extensions/app_colors.dart:138-174` | `STYLE-SIZE` | nit | Twenty-five `!` assertions on `Color.lerp` results, none with the nearby proof the rule asks for. | Add one local non-null guard or a small helper that proves it once. |
| THM-016 | `lib/core/theme/fonts/app_text_styles.dart:11` | `PERF-1` | nit | `_quran` is `static final` although every field in it is const; `_app` beside it is const. | Make it const. |
| THM-017 | `lib/core/theme/fonts/app_text_styles.dart:68`, `:215` | `UI-14` | nit | The style names mix a value family with role suffixes: `font12W700PrimaryCategory` carries a component role, and `fontZikrW700Primary` leaves the size family by taking `size` as a parameter. | Keep one naming family; move the reading-size variant beside the reading settings. |
| THM-018 | `lib/core/theme/fonts/app_text_styles.dart:50`, `:57`, `:71`, `:159`, `:202`, `:210`, `:218` | `UI-TEXT` | nit | `height` is set on seven of the thirty-two styles, so two styles of the same size can differ in line height depending on which one a widget picks. | Set `height` on every style of a size, or on none. |
| THM-019 | `test/core/theme/assets_extension_test.dart:1-30` | `TEST-WHAT` | minor | Two widget tests cover `context.image`, which no view uses; the suite pins dead code in place. | Delete with THM-013, or cover it only once it has a reader. |
| THM-020 | `test/core/constants/app_strings_test.dart:5-20` | `TEST-WHAT` | minor | Three of 258 strings are tested. Nothing enforces the copy contract the file header states (no `!`, no `…`, `؟` only in dialog questions, no duplicates, no dead strings), and one dead string survives at `:329`. | Add one contract test that scans `AppStrings` for punctuation, duplicate values and unreferenced keys. |
| THM-021 | `test/core/theme/`, `test/core/constants/` | `TEST-4` | minor | No test exists for `app_theme.dart` (slot mapping and `AppColors` parity), `app_sizes.dart` (the 0.8–1.3 clamp and `textBlockMinHeight`), `app_icons.dart`, `app_constants.dart`, `app_durations.dart`, `app_assets.dart`; only `app_scroll_behavior` and `app_strings` have counterparts. | Add the missing unit tests, starting with the size clamp and the theme slot parity. |
| THM-022 | `lib/core/constants/app_sizes.dart:14-46` | `UI-15` | minor | Five `BuildContext` layout helpers sit in the size-token holder: `keyboardHeight`, `appBarInset`, `maxSheetHeight`, `maxSheetBodyHeight`, `textBlockMinHeight`. `UI-15` puts `BuildContext` sugar in `ContextExtensions`, which already exists (`lib/core/utils/context_extension.dart:9`) and already reads `MediaQuery` there (`sizeClass`, `:47-53`). THM-006 and THM-007 flag two of these for their arithmetic and naming, not for living in the token file | Move the five onto `ContextExtension` (`context.keyboardHeight`, `context.maxSheetBodyHeight`) and leave `AppSize` with tokens plus `init` |

## Dismissed

| Location | Rule | Why it is not a violation |
|---|---|---|
| `lib/core/theme/extensions/app_colors.dart:74-234` | `UI-10` | All 25 colors appear in the constructor, fields, `copyWith`, `lerp`, `light` and `dark`. Parity holds. |
| `lib/core/theme/colors/colors_light.dart:7`, `colors_dark.dart:7` | `UI-7` | `Color(0x…)` appears only in the palette files and `app_colors_common.dart`. |
| `lib/core/theme/app_theme.dart:18-21` | `UI-3` | `NoSplash` is set and splash, highlight and hover are transparent. |
| `lib/core/theme/colors/colors_light.dart:18`, `colors_dark.dart:18` | `UI-3` | Contrast ratios are stated in the usage comments; no approved value was changed. |
| `lib/core/constants/app_sizes.dart:49-51` | `PROJ-OVR-5` | Breakpoints exist as tokens and are not used for layout, which is the recorded override. |
| `lib/core/constants/app_sizes.dart:56-61` | `PROJ-OVR-2` | Scaled getters, not const, resolved after `AppSize.init`. Override followed. |
| `lib/core/constants/app_sizes.dart:21` | `UI-11` | `minTapTarget` is unscaled on purpose and carries the reason in a comment. |
| `lib/core/constants/app_constants.dart:70-80` | `UI-7` | Opacity values live here and are the `AppConstants.opacity*` set the rule asks for. |
| `lib/core/constants/app_strings.dart:92`, `:115`, `:127`, `:129`, `:149` | `PROJ-COPY` | All five `؟` occurrences are dialog questions. No `!` or `…` anywhere in the file. |
| `lib/core/constants/app_strings.dart` (whole file) | `PROJ-COPY` | No duplicate string values; parameterised strings are static functions. |
| `lib/core/theme/icons/app_icons.dart:24`, `:39`, `:62`, `:70` | `UI-1` | `Icons.*` is referenced only from `AppIcons`, which is the sanctioned home. |
| `lib/core/theme/icons/app_icons.dart` (whole file) | `UI-1` | Every icon used by a widget resolves through `AppIcons`; no raw `IconData` literal in `lib/` outside this file. |
| `lib/core/theme/app_theme.dart:16-17` | `UI-LAYOUT` | The `Scaffold` background is set on the theme, not on a `Scaffold` or root container. |
| `lib/core/theme/app_scroll_behavior.dart:1-18` | `AGENTS-5` | Overscroll is disabled app-wide through `AppScrollBehavior`. |

## Notes for the next auditor

- Pass 2 measured the icon set in `app_icons.dart`: 61 icons, 47 from Solar, 10 from Flutter Islamic Icons and 4 from Material (`Icons.check_rounded` `:24`, `Icons.fingerprint_rounded` `:39`, `Icons.wc` `:62`, `Icons.child_care` `:70`), so `Icons.check_rounded` sits beside `SolarIconsBold.checkCircle` at `:23` as a second check mark in another stroke weight. No rule in the index covers which family the set is drawn from, and `UI-1` is satisfied because every reference is inside `AppIcons` (see Dismissed), so it is not a row here. It belongs in `ui-consistency/` as a preference, or in `docs/decisions.md` as a recorded exception for the four glyphs that have no Solar equivalent.

- `project.md:44` lists the dependencies but omits `device_preview` and `flutter_localizations`, both of which are in `pubspec.yaml` (`:13`, `:30`). Ground rule 3 marks this a doc violation; it belongs in `config/config.md` or `docs/docs_root.md`, not here.
- `AppColorsCommon.successColor` is the only fixed feedback color in use; when the feedback surfaces are audited, check whether the warning and info tokens (THM-009) were meant for them.
- `lib/features/quran/presentation/views/quran_view.dart:178` carries a commented-out `svgBannerColor` line. Out of my scope, recorded for the qibla-quran auditor.

# UI

Load when: building or changing views, themes, text, layout, scrolling, animation, forms, overlays.
Base: Flutter docs and the official `flutter-*` skills. This file records our structure and deltas.

## Design tokens
Structure is fixed across projects; VALUES live in `project.md`.
```
lib/core/theme/
  colors/      app_colors.dart (+ colors_light.dart, colors_dark.dart when there are 2+ themes)
  extensions/  theme extension(s) exposing the colors/assets that differ per theme
  font/        app_font_family.dart, app_text_styles.dart
  icons/       app_icons.dart    every icon used in the app, referenced only from here
lib/core/constants/  app_sizes.dart, app_durations.dart, assets, keys
```
1. Widgets never contain raw `Color(...)`, `Colors.*`, font sizes, magic paddings/radii/durations, or `Icons.x` / `Icon(...)` data literals. Use tokens; icons come from `AppIcons`.
2. One theme only: plain `ThemeData`, no extension needed. Two or more themes: `ThemeExtension` exposing `context.color.*` holding light/dark values; colors common to all themes are used directly. Never branch on `context.isDark` inside widgets.
3. Map every Material 3 `ColorScheme` slot explicitly and set `NoSplash` so framework defaults never leak. Add a short usage comment above every color declaration.
4. Size and duration tokens are `const`, named by value (`AppSize.p16`, `AppDurations.ms200`). Never name a token by its use. Scale a value by screen only when the design needs it, in the widget, not in the token.
5. Light and dark both exist from the first view if the project ships dark.
6. Figma to tokens: map variables/styles once. A Figma value off the scale: use the nearest token and log it in `docs/decisions.md`. Never hardcode.
7. Raw `Color(0x...)` lives only in palette files; `Colors.*` never appears in `lib/`. Opacity is always `withValues(alpha:)` with an `AppConstants.opacity*` value, never a raw alpha literal. Painters receive already-resolved colors (no `BuildContext`); reusable widgets may expose `Color?` escape hatches that default to tokens.
8. Error roles are split: theme-aware `errorText` feeds text, icons and `ColorScheme.error`; a fixed common error color feeds error borders, filled destructive actions and `errorContainer`. Also map the non-obvious slots explicitly (`outline`/`outlineVariant` share the divider color, `surfaceTint` is `primary`, `shadow`/`scrim` are black).
9. Overlay surfaces resolve `context.color.*` inside the overlay builder, never before calling `show...`; a sheet route is transparent and resolves its surface inside the builder.
10. Adding a theme-dependent color updates both palettes and every `AppColors` location (constructor, field, `copyWith`, `lerp`, light, dark). Keep token names identical across palettes and never duplicate a common color in them. Reuse a token before adding one; verify contrast against the real background and report a bad approved value instead of silently changing it.
11. Size tokens that are scaled getters resolved after app init can never be `const` defaults or appear inside `const` widgets: resolve them in `build()` and never cache them. Only unscaled metrics are const-safe.
12. `AppGap` takes `p*` tokens (`.h` is vertical, `.w` horizontal); `h*` / `w*` are dimensions for `height` / `width`. A `SizedBox` that constrains a child is not spacing.
13. Classify padding by what it touches, never by value: screen-edge gutters use the composite screen tokens (`shp` sides, `stp` top, fixed bottom inset); padding inside a card, sheet, tile, field or dialog is a plain `p*`.
14. Scale families are value-named (`p16`, `h48`); component metrics are role-named (`borderWidth`, `tooltipRadius`). Never mix the two in a group or repeat the value in a role name.
15. `AppConstants` owns everything that is not a pixel or duration (limits, ratios, keys); input rules live in `AppValidators`; `BuildContext` sugar lives in `ContextExtensions`.

## Widgets
- Compose small widget CLASSES, never `_buildX()` helpers; mark them `const`.
- `presentation/views/` holds routed views that wire the cubit; `presentation/widgets/` holds the small parts (stateless: take state + callbacks). Shared widgets live in `core/widgets`; promote on the second real use.
- Every view handles ALL states: loading, empty, error (with retry), offline, content. The spec lists them.
- A view that only needs to show a state uses one shared state widget (empty/error/loading) rather than a per-view copy.
- Loading skeletons are built from the real widget tree with dummy data (e.g. `skeletonizer`), never a parallel hand-drawn layout that drifts from the real one. Stop shimmer under reduce-motion.
- Check `core/widgets/` first: re-implementing an existing core widget (button, card, field, divider, state view, overlay) is forbidden. Search before assuming it does not exist.
- `AppStateView` (named constructors) is the only empty, error, permission and guidance widget; `AppStateStrip` is the one-line retry strip. Features never build their own or keep wrapper files. Not for loading (skeleton) or a minor failure (`AppToast`).
- **Sheet anatomy:** drag handle → `AppSheetHeader` (close/back, title, optional save/delete) with a divider → `AppSheetBody`. Every field or option is a row inside the body card; `AppSheetBody` owns the scroll ceiling (never wrap its list in `Flexible` + `shrinkWrap`), and the keyboard inset is applied once.
- **Dialog anatomy:** open with `AppDialog.show`; the themed surface is resolved in the builder; the header is `AppSheetHeader` (close first, start-aligned title). In a two-action confirmation the filled primary comes first in the `Row` (right in RTL); destructive confirmations use the destructive variant.
- Private parts are `_Noun` classes in their consumer's file (no `Widget` suffix); one public class per file named after it; no `part`, `export` or barrel files.
- Never create a controller, focus node or subscription in `build()`; dispose all of them. Avoid `Opacity` for simple elements (bake the alpha into the color); `Opacity` is for complex subtrees only.
- Guard double-fire with a flag or a `ValueNotifier`; `unawaited` fire-and-forget futures; check `mounted` after every `await`; use `context.popOnce()` so a double tap cannot pop twice. Text `ValueKey`s label trees that change across states and double as test hooks.

Overflow:
| Situation | Rule |
|---|---|
| Primary content | no `maxLines` limit |
| Compact label, badge, button | `maxLines` + `TextOverflow.ellipsis` |
| `Text` or `Column` inside a `Row` | `Expanded` or `Flexible` |
| `Row` inside a `Row` | `mainAxisSize: MainAxisSize.min` |
| Height from `style.fontSize` | pass through `MediaQuery.textScalerOf` |

Primary text stays readable in full; an ellipsized button label is a design failure (shorten the string).

## Layout, scrolling, safe area
- Layout is driven by available space (`LayoutBuilder`, `MediaQuery.sizeOf`, `context.sizeClass`), never by device model or `Platform`. Breakpoints are tokens; the spec defines compact/medium/expanded behavior. Must hold on small phone, large phone, tablet/landscape, 200% text scale, long translations; no fixed heights for text containers.
- **Edge-to-edge:** enable `SystemUiMode.edgeToEdge` once at startup and apply `context.systemUiOverlay(child)` at the app root. Forbid per-screen `SystemUiOverlayStyle`, `immersive`, or `leanBack`.
- **Safe area:** scrollables are NOT wrapped in `SafeArea` (it clips content while scrolling). Let the scrollable reach the screen edge; use `SliverSafeArea` or padding from `MediaQuery.paddingOf(context)` (at least the bottom, so the last item clears the gesture bar). Fixed (non-scrolling) content uses `SafeArea`. Bottom clearance is in-scroll padding, never a `Scaffold.bottomNavigationBar` inset bar: the last sliver (or padding around a fill-remaining sliver) carries `sbp + MediaQuery.paddingOf(context).bottom` (a custom height only where a screen already used one, e.g. p32). Pass `bottom: false` to `SliverSafeArea` only when that in-scroll padding already accounts for the inset. Read system padding through `ContextExtension` (`context.topPadding` / `context.bottomPadding`); do not call `MediaQuery.paddingOf` in widgets. `Scaffold` + `AppBar` already handle the top inset.
- Screen-level scroll container: `CustomScrollView` with slivers when there is an app bar or mixed content; `ListView.builder` is fine for a simple list. A `ListView`/`GridView` wrapped with `shrinkWrap` inside a scroll view loses laziness: avoid.
- Every branch of a `switch`/`BlocBuilder` inside a `sliver:` slot must return a sliver. Tab-bar root `CommonSliverAppBar` passes `showBack: false`. `Scrollable.ensureVisible` and drag boundaries subtract `context.appBarInset`.
- A max content width on tablets lives inside the child (e.g. `Align` + constrained box) or in the sliver padding, never around the `CustomScrollView`.
- Do not nest a second screen-level scrollable inside a sliver. A bounded inner scroll area is allowed only as a deliberate part of a fixed layout (e.g. long reading text inside a card).
- A view whose content fits must not scroll (`ScrollPosition.extentAfter == 0`), and its app bar must not be draggable away. If it can scroll, pin the app bar.
- Do not use `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`: it cannot answer intrinsic-size queries and crashes. Read `SliverLayoutBuilder.remainingPaintExtent` at the sliver level and pass it down.
- Optional (decide per project): a widget test asserting `extentAfter == 0` for a fitting configuration (also assert a scrollable was found, so a missing one fails) and a positive test with tall content asserting `extentAfter > 0`.
- Disable overscroll app-wide via `AppScrollBehavior` on `MaterialApp`.
- Never set a background color on `Scaffold` or a root container; the theme owns it.
- Root `Column` uses `.stretch`; inner Columns use `.start` (`.center` only when the design centers). Never `CrossAxisAlignment.end`: in RTL it is the physical left and flips inside LTR subtrees. Use `.start`, `MainAxisAlignment.end`, `Align` or a `Spacer`.
- Row child order follows the writing direction: under RTL the first child sits at the right, so map the Figma array deliberately (visually leftmost = last child) unless the subtree is explicitly LTR.
- `TextAlign.start`, `.center` or `.justify`; never `.left` / `.right`.
- List rhythm is bottom padding on each item, not separator widgets.
- `Stack` only for genuine overlap: `StackFit.loose` for content-sized overlays, `expand` for full-surface layers; give `AnimatedSwitcher` fixed surrounding space so a swap never jumps the layout.
- `SingleChildScrollView` only in content-sized overlays (dialogs), never for a screen. Exception: `AppStateView` screen variant uses `SingleChildScrollView` inside a sliver/screen for tall step lists (bounded by the sliver remainder, so fitting states do not scroll while tall ones can).

## Text
- Respect the system text scale. Never lock it to 1. If a layout truly breaks, clamp to a reasonable maximum (about 1.5 to 2.0) and log the reason in `docs/decisions.md`.
- All text styles come from `AppTextStyles`; no inline `TextStyle` with literal sizes.
- Font family comes from `ThemeData.fontFamily`, never a `textTheme` override.
- No `.copyWith` on an app style in UI code; use the sanctioned override helper. A style name describes its actual color role.

## Localization and RTL
- gen-l10n with ARB files from the first view, even for one language (`l10n.yaml`, template `app_en.arb`, `nullable-getter: false` so a missing key is a compile error). Access strings via `context.l10n`. No user-visible string literals in Dart. Keys camelCase `featureElementPurpose`. Typed placeholders; plurals/select via ICU, no concatenation. When runtime language switching is unsupported, omit `MaterialApp.locale` so the app follows the OS locale.
- Directional geometry only: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `BorderRadiusDirectional`, `TextAlign.start/end`, `MainAxisAlignment.start/end`. Physical `left/right` only when intentional (comment why).
- Never force a root `Directionality`; direction follows the locale. A Row/Column order mirrored against Figma is project-specific: record it in `project.md`.
- Mirror directional icons (back, forward, progress); do not mirror logos or media-playback controls. `Icons.adaptive.*` where available (declared in `AppIcons`).
- Dates, numbers, plurals via `intl`; store canonical values, format at render. Fonts must cover every shipped script (Arabic diacritics if the content has them); test real rendering. Test mixed Arabic/Latin/number runs.
- Verify each view in every shipped locale (including RTL) and at large text scale.
- Production direction comes from the locale; tests inject `Directionality`. LTR islands are only for numbers and counters, and custom painters take an `isRtl` flag.

## Accessibility (baseline: WCAG 2.1 AA)
- Tap targets at least 48x48 dp. Contrast at least 4.5:1 (3:1 large text). Never color alone for state.
- Use `AppPressable` for taps (fade-only, 48x48 floor, single-finger guard); forbid `GestureDetector`/`InkWell` for taps.
- `Semantics`/`tooltip` for icon-only buttons and meaningful images; exclude decorative images. Logical focus/reading order.
- Honor reduce-motion via `context.reduceMotion` (`MediaQuery.disableAnimationsOf`).
- Verify: widget tests with `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`, plus a manual TalkBack/VoiceOver pass on new views.
- One action = one semantic node. Add `semanticLabel` when the visible content is not enough; use `excludeChildSemantics: true` only together with it and only when the inner text is decorative or repeats it; never exclude when the surface holds nested actions.
- The pressable owns the semantics node (`button`, `enabled`, `onTap`, `onLongPress`) and supports keyboard activation. Cards are not buttons; counters expose `Semantics(value:)`; selectable chips use `Semantics(selected:)`.

## Forms and input
`Form` + `TextFormField`; validators return l10n messages (validators in `core/utils` or feature `domain/validators`); validate on submit and blur, not every keystroke by default. Set `keyboardType`, `textInputAction`, `autofillHints`. Dismiss keyboard at the app root via `context.unfocus()` (forbid per-screen tap-to-unfocus `GestureDetector`s) and on submit/scroll. Disable submit while pending. Preserve input across rebuilds and rotation. `AppTextField` owns its hint style, radius and padding; never restyle a field. Validate again before saving (cubit/use case) and sanitize stored values when reading.

## Animation
Prefer implicit animations. `AnimationController` only when needed, always disposed. Durations/curves from tokens. Animation never blocks interaction and respects reduce-motion. Page transitions follow router configuration.
- Reduce motion: use `Duration.zero` or jump the controller to its end; tests inject `MediaQuery(disableAnimations: true)`.
- Overlay motion comes from shared motion tokens (dialog, sheet, toast, anchored menu); framework-owned transitions (tooltip, dropdown, time picker) stay themed but keep their transitions.

## Overlays and feedback
Use `AppToast` (forbid `SnackBar`), dialogs, and bottom sheets: triggered from cubit state via `BlocListener` (use `listenWhen: previous is! Error && current is Error` so one failure shows one message), text from l10n, one shared helper per type, content widgets separate from the show helper. Destructive actions need confirmation. A modal sheet is already height-bounded. Resolve overlay colors inside the builder, not when the route opens, so an open overlay follows a live theme switch. Pop routes once via `context.popOnce()`; sheets return typed nullable results.

- Each overlay type has one implementation or theme owner; a new call site uses it instead of a new `Dialog`, route or popup. Open overlays through static `show` methods on a non-widget class and return typed results.
- **Sheet contract:** one entry (`show`), scroll-controlled and root navigator by default; height ceilings from the viewport (`context.maxSheetHeight`, `context.maxSheetBodyHeight`) and keyboard height counted once; typed nullable results popped once with `context.popOnce()` after a `mounted` check; nested sheets are sequential and return `true`; back interception belongs to the content that needs it (`PopScope` in `AppFormSheet`), not to the sheet entry; the drag handle exists only when dragging is enabled.
- **Toast:** one at a time, top-center, short lifetime, identical messages debounced, max width `AppSize.w640`, non-interactive; replacing a toast dismisses it immediately.
- Use the app wrappers for time pickers, dropdowns and tooltips so theming stays consistent; never call the framework widget directly at a call site. `AppFormSheet` is reusable content, not a route or visual identity; `AppSheetHeader` is shared by sheets and dialogs.

## Fidelity check (before done)
Compare with Figma at the same size: spacing, type, color, every state, dark mode. List deliberate deviations in `docs/decisions.md`. The developer takes the documentation screenshots.

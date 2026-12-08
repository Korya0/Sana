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

## Widgets
- Compose small widget CLASSES, never `_buildX()` helpers; mark them `const`.
- `presentation/views/` holds routed views that wire the cubit; `presentation/widgets/` holds the small parts (stateless: take state + callbacks). Shared widgets live in `core/widgets`; promote on the second real use.
- Every view handles ALL states: loading, empty, error (with retry), offline, content. The spec lists them.
- A view that only needs to show a state uses one shared state widget (empty/error/loading) rather than a per-view copy.
- Loading skeletons are built from the real widget tree with dummy data (e.g. `skeletonizer`), never a parallel hand-drawn layout that drifts from the real one. Stop shimmer under reduce-motion.

## Layout, scrolling, safe area
- Layout is driven by available space (`LayoutBuilder`, `MediaQuery.sizeOf`, `context.sizeClass`), never by device model or `Platform`. Breakpoints are tokens; the spec defines compact/medium/expanded behavior. Must hold on small phone, large phone, tablet/landscape, 200% text scale, long translations; no fixed heights for text containers.
- **Edge-to-edge:** enable `SystemUiMode.edgeToEdge` once at startup and apply `context.systemUiOverlay(child)` at the app root. Forbid per-screen `SystemUiOverlayStyle`, `immersive`, or `leanBack`.
- **Safe area:** scrollables are NOT wrapped in `SafeArea` (it clips content while scrolling). Let the scrollable reach the screen edge; use `SliverSafeArea` or padding from `MediaQuery.paddingOf(context)` (at least the bottom, so the last item clears the gesture bar). Fixed (non-scrolling) content uses `SafeArea`. Pass `bottom: false` to `SliverSafeArea` when a bottom bar owns that edge. `Scaffold` + `AppBar` already handle the top inset.
- Screen-level scroll container: `CustomScrollView` with slivers when there is an app bar or mixed content; `ListView.builder` is fine for a simple list. A `ListView`/`GridView` wrapped with `shrinkWrap` inside a scroll view loses laziness: avoid.
- Every branch of a `switch`/`BlocBuilder` inside a `sliver:` slot must return a sliver. Tab-bar root `CommonSliverAppBar` passes `showBack: false`. `Scrollable.ensureVisible` and drag boundaries subtract `AppSize.appBarInset(context)`.
- A max content width on tablets lives inside the child (e.g. `Align` + constrained box) or in the sliver padding, never around the `CustomScrollView`.
- Do not nest a second screen-level scrollable inside a sliver. A bounded inner scroll area is allowed only as a deliberate part of a fixed layout (e.g. long reading text inside a card).
- A view whose content fits must not scroll (`ScrollPosition.extentAfter == 0`), and its app bar must not be draggable away. If it can scroll, pin the app bar.
- Do not use `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`: it cannot answer intrinsic-size queries and crashes. Read `SliverLayoutBuilder.remainingPaintExtent` at the sliver level and pass it down.
- Optional (decide per project): a widget test asserting `extentAfter == 0` for a fitting configuration (also assert a scrollable was found, so a missing one fails) and a positive test with tall content asserting `extentAfter > 0`.
- Disable overscroll app-wide via `AppScrollBehavior` on `MaterialApp`.

## Text
- Respect the system text scale. Never lock it to 1. If a layout truly breaks, clamp to a reasonable maximum (about 1.5 to 2.0) and log the reason in `docs/decisions.md`.
- All text styles come from `AppTextStyles`; no inline `TextStyle` with literal sizes.

## Localization and RTL
- gen-l10n with ARB files from the first view, even for one language (`l10n.yaml`, template `app_en.arb`, `nullable-getter: false` so a missing key is a compile error). Access strings via `context.l10n`. No user-visible string literals in Dart. Keys camelCase `featureElementPurpose`. Typed placeholders; plurals/select via ICU, no concatenation. When runtime language switching is unsupported, omit `MaterialApp.locale` so the app follows the OS locale.
- Directional geometry only: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `BorderRadiusDirectional`, `TextAlign.start/end`, `MainAxisAlignment.start/end`. Physical `left/right` only when intentional (comment why).
- Never force a root `Directionality`; direction follows the locale. A Row/Column order mirrored against Figma is project-specific: record it in `project.md`.
- Mirror directional icons (back, forward, progress); do not mirror logos or media-playback controls. `Icons.adaptive.*` where available (declared in `AppIcons`).
- Dates, numbers, plurals via `intl`; store canonical values, format at render. Fonts must cover every shipped script (Arabic diacritics if the content has them); test real rendering. Test mixed Arabic/Latin/number runs.
- Verify each view in every shipped locale (including RTL) and at large text scale.

## Accessibility (baseline: WCAG 2.1 AA)
- Tap targets at least 48x48 dp. Contrast at least 4.5:1 (3:1 large text). Never color alone for state.
- Use `AppPressable` for taps (fade-only, 48x48 floor, single-finger guard); forbid `GestureDetector`/`InkWell` for taps.
- `Semantics`/`tooltip` for icon-only buttons and meaningful images; exclude decorative images. Logical focus/reading order.
- Honor reduce-motion via `context.reduceMotion` (`MediaQuery.disableAnimationsOf`).
- Verify: widget tests with `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`, plus a manual TalkBack/VoiceOver pass on new views.

## Forms and input
`Form` + `TextFormField`; validators return l10n messages (validators in `core/utils` or feature `domain/validators`); validate on submit and blur, not every keystroke by default. Set `keyboardType`, `textInputAction`, `autofillHints`. Dismiss keyboard at the app root via `context.unfocus()` (forbid per-screen tap-to-unfocus `GestureDetector`s) and on submit/scroll. Disable submit while pending. Preserve input across rebuilds and rotation.

## Animation
Prefer implicit animations. `AnimationController` only when needed, always disposed. Durations/curves from tokens. Animation never blocks interaction and respects reduce-motion. Page transitions follow router configuration.

## Overlays and feedback
Use `AppToast` (forbid `SnackBar`), dialogs, and bottom sheets: triggered from cubit state via `BlocListener` (use `listenWhen: previous is! Error && current is Error` so one failure shows one message), text from l10n, one shared helper per type, content widgets separate from the show helper. Destructive actions need confirmation. A modal sheet is already height-bounded. Resolve overlay colors inside the builder, not when the route opens, so an open overlay follows a live theme switch. Pop routes once via `context.popOnce()`; sheets return typed nullable results.

## Fidelity check (before done)
Compare with Figma at the same size: spacing, type, color, every state, dark mode. List deliberate deviations in `docs/decisions.md`. The developer takes the documentation screenshots.

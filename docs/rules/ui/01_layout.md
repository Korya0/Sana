# Layout Rules — Screen Shell, Alignment, Direction

How a screen is laid out, and how it stays correct in an always-RTL app.

Colors, sizes and text styles come from
[`../design_system/01_theme.md`](../design_system/01_theme.md) and
[`../design_system/02_tokens.md`](../design_system/02_tokens.md).
Strings and wording are in [`03_text.md`](03_text.md).

---

## 1. Screen shell

**Every app-owned route-level screen uses `CustomScrollView`.** There is one
template:

```dart
Scaffold(
  body: CustomScrollView(
    slivers: [
      const CommonSliverAppBar(title: AppStrings.screenTitle), // optional
      SliverPadding(
        padding: AppSize.shp,
        sliver: AppSliverList(
          itemCount: items.length,
          itemBuilder: (context, index) => ItemCard(item: items[index]),
        ),
      ),
    ],
  ),
  bottomNavigationBar: const AppScreenBottomInset(),
)
```

**Without an app bar** — the safe area still lives **inside** the scrollable, as a
sliver. Never wrap the scroll view:

```dart
Scaffold(
  body: CustomScrollView(
    slivers: [
      SliverSafeArea(
        bottom: false, // the fixed bottom inset handles the screen edge
        sliver: SliverPadding(
          padding: AppSize.shp.copyWith(top: AppSize.stp),
          sliver: AppSliverGrid.extent(
            maxCrossAxisExtent: AppSize.w140,
            itemCount: items.length,
            itemBuilder: (context, index) => ItemCard(item: items[index]),
          ),
        ),
      ),
    ],
  ),
  bottomNavigationBar: const AppScreenBottomInset(),
)
```

`AppSliverGrid` has **zero** call sites in `lib/` today. The one real grid is
hand-built from `AppActionToolbarContainer` rows in the Azkar home, which is the
documented exception. Its API `padding` default remains `EdgeInsets.zero`;
changing that default is a separate API decision, so wrap it in `SliverPadding`
like every other sliver.

### 🚫 Never wrap `CustomScrollView`

`SafeArea` and `Padding` **outside** the scroll view shrink the viewport itself.
The content is clipped at that inner edge, so it can never flow under the status
bar, and the padding becomes a fixed band that never scrolls — the scroll looks
"cut from the top".

| Forbidden | Use instead |
|---|---|
| `SafeArea(child: CustomScrollView(...))` | `SliverSafeArea(sliver: ...)` inside `slivers` |
| `Padding(child: CustomScrollView(...))` | `SliverPadding` around the sliver |
| `Container(padding: ...)` around `CustomScrollView` | same as above |
| Padding the `Scaffold` body | same as above |

**With an app bar:** no wrapper at all. `SliverAppBar` applies the top
`MediaQuery` inset itself; wrapping it in `SafeArea` double-pads and breaks the
collapse/floating behaviour.

| Surface | Top inset handled by |
|---|---|
| Screen with app bar | `CommonSliverAppBar` (automatic) |
| Screen without app bar | `SliverSafeArea` — first sliver |
| Dialog / bottom sheet | `SafeArea` **outside** is fine — there is no screen viewport to protect |
| Quran reader | `QuranLibraryScreen` owns its full-screen layout and safe area |

### Shell shapes

Every screen is one of six shells:

| Shell | Structure |
|---|---|
| App-bar | `Scaffold` → `CustomScrollView` with `CommonSliverAppBar` as the first sliver |
| No-app-bar | `Scaffold` → `CustomScrollView` with `SliverSafeArea` as the first sliver |
| Tab shell | Outer `Scaffold` owning `AppBottomNavBar`; each branch is a full screen with its own `Scaffold` |
| Overlay | Dialog / bottom sheet content, sized to its surface (see Exceptions) |
| Library reader | `QuranLibraryScreen` owns its full-screen layout and safe area |
| Error shell | `Scaffold` → `CustomScrollView` → `SliverFillRemaining(hasScrollBody: false)` |

The tab shell is the only nested-`Scaffold` structure: the outer `Scaffold`
owns `AppBottomNavBar`, and every branch below it is a complete screen with its
own `Scaffold`. Every `CustomScrollView` lives under `Scaffold.body`; never nest
one in another scroll view or a box layout.

### Safe area

`SafeArea` (the box widget) never handles the **top** inset on a screen. The top
inset belongs to `SliverSafeArea`, which is always the **first** sliver, or to
`SliverAppBar`. Pass `bottom: false` to `SliverSafeArea` whenever the screen has
a bottom bar or fixed bottom inset, because that edge is owned by
`AppScreenBottomInset`. The box `SafeArea` is only for overlays, where there is
no screen viewport to protect.

### App bar

`CommonSliverAppBar` is the only `SliverAppBar` factory and is built in one
place. It defaults to `floating` + `snap`; pass `isPinned: true` when the screen
can scroll (see [`05_scroll.md`](05_scroll.md) §4). Tab-bar roots pass
`showBack: false`, because a nested navigator can report `canPop` while a sheet
or dialog is open even though the tab has no screen to return to.

### The only scroll decision: section contract

There is no second scroll-view template. The scroll container is always
`CustomScrollView`; what changes is what each **section** returns.

| Section content | Returns | Placed in `slivers` as |
|---|---|---|
| Fixed content — header, text, form, one card | a plain `Widget` | `SliverToBoxAdapter(child: ...)` |
| Dynamic list | a sliver | `AppSliverList(...)` |
| Dynamic grid | a sliver | `AppSliverGrid.extent(...)` / `AppSliverGrid.count(...)` |
| Empty / error state in a full screen | a sliver | `SliverFillRemaining(hasScrollBody: false, ...)` |
| Group of slivers | a sliver | `SliverMainAxisGroup(slivers: [...])` |

**Every branch must return a sliver.** If a `switch` / `BlocBuilder` in a
`sliver:` slot returns a box on any branch, layout dies with
`RenderSliverPadding expected a child of type RenderSliver`.

| State | Wrap it in |
|---|---|
| Empty / error that fills the screen | `SliverFillRemaining(hasScrollBody: false, child: ...)` |
| Small box between sections | `SliverToBoxAdapter(child: ...)` |

### 🚫 Forbidden scroll widgets

| Forbidden | Use instead |
|---|---|
| `ListView` · `ListView.builder` · `ListView.separated` | `AppSliverList` |
| `GridView` · `GridView.builder` · `GridView.count` · `GridView.extent` | `AppSliverGrid` |
| `ListView` inside `SliverToBoxAdapter` | put the sliver directly in `slivers` |
| `shrinkWrap: true` + `NeverScrollableScrollPhysics` as a layout workaround | a sliver |
| `SingleChildScrollView` on a screen | `CustomScrollView` |

See [`05_scroll.md`](05_scroll.md) for the zero-extent invariant and the mandatory measurement test that catches a screen scrolling when its content fits.

`SingleChildScrollView` survives in **one** place only: content-sized overlays
(dialogs), where the box must size itself to its child. A dialog is not a
screen; see **Exceptions** below.

### Why

- `CustomScrollView` is the only container that supports a sliver app bar
  (`floating` / `snap` / `pinned` / collapsing), pull-to-refresh, sticky
  headers and mixed sliver content in one scroll.
- Laziness comes from the **builder-based sliver**, not from the scroll view.
  `AppSliverList` / `AppSliverGrid` build only what is near the viewport;
  `SingleChildScrollView` + `Column` builds everything up front.

### Global rules

- Never set a background color on `Scaffold` or on a root container — the theme
  owns it.
- **Root Column → `.stretch`. Inner Columns → `.start` only.**
- Horizontal screen gutters use `AppSize.shp`. Top spacing is a `SliverPadding`
  with a token chosen by role: `AppSize.stp` for forms, `AppSize.p8` for readers
  and skeletons, `AppSize.p12` for a section header. Screen-bottom spacing uses
  `AppScreenBottomInset` (`AppSize.sbp`). Azkar/tasbeeh counter readers use
  `AppSize.p32` in that inset. The Quran reader is library-managed and keeps
  its own full-screen layout. Padding inside a card, sheet or tile uses a plain
  `p*` token (see
  [`../design_system/02_tokens.md`](../design_system/02_tokens.md) §2).
- Every app-owned route-level screen except the Quran reader reserves its
  bottom clearance in `Scaffold.bottomNavigationBar` with
  `AppScreenBottomInset`. This keeps the gap fixed at the screen edge across
  loaded, loading and error states; never append a bottom gap after the last
  sliver item.
- Overscroll is off app-wide: `AppScrollBehavior` (set on `MaterialApp` in
  `SanaApp`) clamps the physics and drops the glow / stretch indicator. Never
  re-enable it locally.
- Only `CustomScrollView` + real slivers: no `ListView`/`GridView`, no
  `shrinkWrap` workaround, and every `slivers` branch returns a sliver.
- List rhythm is bottom padding on each item, not separator widgets: give the
  item a `Padding(bottom: ...)` and let the list carry no trailing separator.
- Cards and text lists cap at `AppSize.contentMaxWidth` on tablet widths. The
  cap lives inside the box child (for example `Align` around an infinite-width
  `SizedBox`) or in the `SliverPadding`; it **never** wraps the
  `CustomScrollView`. Grids are wrapped in `SliverPadding` like every other
  sliver (see the `AppSliverGrid` note above).
- The design is portrait-first, and `AppSize.contentMaxWidth` is currently the
  only responsive mechanism; there are no breakpoint layouts.
- Auto-scroll (`Scrollable.ensureVisible`) and drag boundaries subtract
  `AppSize.appBarInset(context)` so content never lands under a pinned app bar.

### Exceptions

| Surface | Scroll widget | Why |
|---|---|---|
| Dialog / confirmation | `SingleChildScrollView` | the dialog sizes to its content; a viewport needs a bounded height |
| Bottom sheet | `Column` (short) or `CustomScrollView` (long) | `showModalBottomSheet` already bounds the height |

---

## 2. 🚫 `CrossAxisAlignment.end` is forbidden everywhere

Banned in both `Column` and `Row`. No exceptions.

| Context | Default | Allowed | Forbidden |
|---|---|---|---|
| Root screen Column | `.stretch` | `.stretch`, `.start`, `.center` | **`.end`** |
| Any inner Column | `.start` | `.start`, `.center` | **`.end`** |
| Any Row | `.center` | `.start`, `.center` | **`.end`** |

```dart
// ❌ FORBIDDEN
Column(crossAxisAlignment: CrossAxisAlignment.end, ...)
Row(crossAxisAlignment: CrossAxisAlignment.end, ...)
```

**Why:** in an RTL app `.end` is the physical left — the trailing edge, which is
almost never what the design wants. And inside any explicitly LTR subtree
(numbers, Latin text, time strings) `.end` silently becomes the physical right,
so the same line moves. `.start` / `.center` follow the writing direction of
their own subtree.

When Figma shows a **right**-aligned element → `CrossAxisAlignment.start` (in RTL
start *is* the right) or `MainAxisAlignment.start`. When it shows a
**left**-aligned element → `MainAxisAlignment.end`, `Align`, or a `Spacer` —
never `CrossAxisAlignment.end`.

---

## 3. 🚫 Row element order is REVERSED relative to Figma

Under RTL, Flutter's `Row` places its **first** child at the **right** edge.
Figma already shows the correct visual result, so copying the Figma array
literally produces a double flip.

- Visually **leftmost** in Figma → **last** child in Flutter.
- Visually **rightmost** in Figma → **first** child in Flutter.

```dart
// Figma (left → right): [السابق]  [التالي]
// ❌ WRONG
Row(children: [_PreviousWidget(), _NextWidget()])
// ✅ CORRECT
Row(children: [_NextWidget(), _PreviousWidget()])
```

**Exception:** inside `Directionality(textDirection: TextDirection.ltr, ...)` —
keep Figma's order.

The same applies to horizontally-ordered `Stack` children and `Positioned`.

**Where directionality comes from:** production RTL comes from the app locale;
tests inject `Directionality` explicitly. LTR islands are only for numbers and
counters, and custom painters take an `isRtl` flag. Directional APIs are the
default; see §4 for the one pinned physical exception.

---

## 4. Asymmetric spacing must be directional

Whenever horizontal spacing differs between the two sides, use
`EdgeInsetsDirectional`. A physical `left`/`right` pair silently means "leading"
in one directionality and "trailing" in the other.

```dart
// ❌ FORBIDDEN — asymmetric, so the sides swap
EdgeInsets.only(left: AppSize.p16, right: AppSize.p8)

// ✅ CORRECT
EdgeInsetsDirectional.only(start: AppSize.p16, end: AppSize.p8)
```

The same rule covers gradient directions and overlay positioning: use
`AlignmentDirectional` and `PositionedDirectional` instead of physical
`left`/`right`.

Same for alignment:

```dart
// ❌
Alignment.centerRight      // physical — flips meaning

// ✅
AlignmentDirectional.centerEnd
```

- `EdgeInsets.all(...)` and `EdgeInsets.symmetric(...)` are fine — they are
  symmetric by construction.
- `Stack` / `Positioned` only for genuine overlap (badges, overlays) — and even
  then, prefer `PositionedDirectional`. Choose `StackFit` by purpose (`loose`
  for content-sized overlays, `expand` for full-surface layers), and give
  `AnimatedSwitcher` fixed surrounding space so a swap never jumps the layout.
- **Pinned corner exception:** the `ReadingItemCard` copy chip and badge sit on
  opposite corners (copy top-right, badge top-left in the RTL app), and a widget
  test pins the physical relation `badge.right < copy.left`. This pair is
  intentionally physical; do not flip, reorder or merge it into one corner.
- Build with `Column` / `Row` / `Expanded` / `Flexible` + `AppGap` first; reach
  for `Stack` only when two things must overlap.

---

## 5. 👆 Tap surfaces

Tap behaviour is a rule set of its own: see [`04_tap.md`](04_tap.md).

In short: every pressable is `AppPressable` (or an app button built on it);
cards keep a solid surface and fade their content, buttons fade as a whole;
the target is at least 48×48 and the whole visible surface is one target;
no ripple, splash, movement, or new visual.

---

## 6. `TextAlign` — use logical values

- Use `TextAlign.start`, `.center` or `.justify`.
- **Never** `TextAlign.right` / `TextAlign.left` copied from Figma — they are
  physical, and the same value means a different side once a subtree changes
  directionality.

---

## 7. Strings inside a widget

```dart
// ✅
Text(AppStrings.prayerTimes)

// ❌ FORBIDDEN
Text('مواقيت الصلاة')
```

No hardcoded Arabic in any widget. Wording, naming and hygiene are in
[`03_text.md`](03_text.md).

---

## 8. Gates

```bash
flutter analyze   # must print: No issues found!
```

### Pre-submit checklist

- [ ] No background color on `Scaffold` or a root container
- [ ] **Every app-owned route screen except the Quran reader is
      `Scaffold → CustomScrollView`** (overlays may scroll differently)
- [ ] **No `ListView` / `GridView` anywhere** — dynamic lists use `AppSliverList`, grids use `AppSliverGrid`
- [ ] **No `SafeArea` / `Padding` / `Container` wrapping `CustomScrollView`** — use `SliverSafeArea` and `SliverPadding`
- [ ] **Screen-edge padding is `shp` horizontally; top spacing is `stp` (forms),
      `p8` (readers/skeletons) or `p12` (section header); the fixed bottom inset
      is `AppScreenBottomInset` (`sbp`), or `p32` for azkar/tasbeeh readers**
- [ ] Top spacing is a `SliverPadding` inside `slivers`, not a wrapper outside the scroll view
- [ ] Slivers are wrapped in `SliverPadding`; no `padding:` argument is passed to `AppSliverList` / `AppSliverGrid`
- [ ] Tab shell: the outer `Scaffold` owns `AppBottomNavBar`; each branch is its own full `Scaffold`
- [ ] `SliverSafeArea` is the first sliver (with `bottom: false` when a bottom bar exists); no box `SafeArea` handles the top inset
- [ ] `CommonSliverAppBar` is `pinned` on any screen that can scroll; tab roots pass `showBack: false`
- [ ] Root Column is `.stretch`; inner Columns `.start` or `.center`
- [ ] **`CrossAxisAlignment.end` used nowhere**
- [ ] **Row children REVERSED relative to Figma's array order**
- [ ] Asymmetric horizontal padding uses `EdgeInsetsDirectional` + `start`/`end`
- [ ] No physical `left`/`right`; no `Alignment.centerRight` (the pinned `ReadingItemCard` corner pair is the only exception)
- [ ] No `TextAlign.right` / `TextAlign.left`
- [ ] Tap surfaces follow [`04_tap.md`](04_tap.md) — fade only (cards: content; buttons: whole), 48×48 floor, one semantic node
- [ ] The screen-bottom inset is fixed in `Scaffold.bottomNavigationBar`, not
      appended after the last item
- [ ] No hardcoded Arabic text
- [ ] Dynamic `Text` has `maxLines` + `overflow` (see [`02_widgets.md`](02_widgets.md) §5)

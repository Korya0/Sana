# Widget Rules — Reuse, Decomposition, States, Overflow

How a screen is broken into widgets, how each one is structured, and how its
states and performance are handled.

Where a widget's file goes and what it is named is in
[`../architecture/01_naming.md`](../architecture/01_naming.md). Comments are in
[`../architecture/03_code_conventions.md`](../architecture/03_code_conventions.md).
Values come from [`../design_system/01_theme.md`](../design_system/01_theme.md)
and [`../design_system/02_tokens.md`](../design_system/02_tokens.md). Layout is
in [`01_layout.md`](01_layout.md).

---

## 1. 🚨 Reuse before you build

> **Before writing ANY custom widget or UI piece, check the core inventory in
> `lib/core/widgets/`.**

Re-implementing an existing core widget — a button, a card, a text field, a
divider, an empty state, an error view — is **strictly forbidden**.

| Purpose | Reuse |
|---|---|
| Buttons | `AppButton` (`AppButtonVariant.primary` / `.secondary` / `.destructive`), `AppIconButton`, `AppTextButton` |
| Press feedback | `AppPressable` — the only tap handler; fade only, no ripple ([rules](04_tap.md)) |
| Cards | `AppInsetCard` (app card identity — inset hairline border), `AppSectionCard` (legacy outer-border section card) |
| Section headers | `AppSectionHeader` |
| Inputs | `AppTextField`, `AppTextAreaField` |
| Views | `AppStateView` — the single widget for empty, error, permission, and guidance states (via named constructors) |
| Dividers & gaps | `AppGap`, `CustomAppDivider` |
| Layout & slivers | `CommonSliverAppBar`, `AppSliverList`, `AppSliverGrid` |
| Overlays | `AppDialog`, `AppBottomSheet`, `AppFormSheet`, `AppSheetHeader`, `AppSheetBody`, `AppTimePicker`, `AppDropdownButton`, `CustomConfirmationDialog`, `AppToast` |

Each overlay type has a shared owner for its visual identity and behavior.
Use these existing core widgets and theme definitions instead of constructing
the overlay directly. The complete inventory and motion rules are documented in
[`06_overlays.md`](06_overlays.md).

### Bottom sheet anatomy (applies to every sheet)
A sheet is always: centered drag handle → `AppSheetHeader` (close/back + title + optional Save) with a full-width divider below it → `AppSheetBody` card, inset from the sheet sides and painted with `scaffoldBackgroundColor`. Every field or option is one row inside that card, separated by a light `AppDivider` with the same small vertical spacing in forms and option sheets. No section titles and no trailing icons — an option is icon + label side by side, with the icon the same color as its label. Restore/delete actions go last in the body card, as red icon + label rows. `AppIconButton`, `AppTextButton` and app-bar actions default to `textPrimary` (black in light); only destructive actions use `errorText`. `AppSheetBody` owns the scroll ceiling (`ConstrainedBox + SingleChildScrollView`); callers must not wrap its list in `Flexible` + `shrinkWrap: true`. Keyboard inset is applied exactly once.

**Sheet header with a delete action:** any form sheet that edits an *existing* record and needs a delete action passes `onDelete` and `isDeleteEnabled: hasExisting` to `AppSheetHeader`. The delete button appears **after** the Save button in the header row, styled with `font14W700Error` (red). It is never shown in create mode (`hasExisting == false`). Do not add a separate delete row in the body card for this case.

**Time pickers:** always use `AppTimePicker.show(context, initialTime: ...)` from `core/widgets/overlays/app_time_picker.dart`. Never call `showTimePicker()` directly — raw calls skip the app-wide theming (primary color for the AM/PM header, design-system surface colors).

**Dropdown popups:** use `AppDropdownButton` from `core/widgets/overlays/app_dropdown_button.dart` so the popup surface, typography, icon and corners stay consistent. Do not add a direct `DropdownButton` at a feature callsite.

**Tooltips:** app themes own the shared tooltip surface, text color and shape. Keep tooltip behavior behind `AppIconButton` where it is an icon action; direct `Tooltip` usage inherits the shared `TooltipThemeData`.

`AppPrimaryButton` and `AppSecondaryButton` stay as thin wrappers over `AppButton`, so existing call sites keep their intent. Change the shared implementation, never a wrapper.

### App dialog anatomy

- Open app-owned dialogs with `AppDialog.show`; it owns the route animation,
  themed surface, `AppSize.r16` corners and horizontal `AppSize.p24` inset.
- Every app-owned modal dialog uses the themed surface (`context.color.secondaryScaffoldBackgroundColor`) resolved inside its dialog builder.
- Use `AppSheetHeader` for the dialog header: the close icon comes first, followed by a start-aligned title. In RTL this puts the close icon on the right; do not center the title or place the close icon after it.
- Put dialog content below the header. Informational and selection dialogs keep their own content; anchored Quran verse menus are contextual overlays and do not need a dialog header.
- For a confirmation with two actions, place the filled primary action first and the outlined secondary/cancel action second in the `Row`. In RTL the primary action is on the right and the secondary action is on the left.
- Use `AppButtonVariant.destructive` for irreversible destructive confirmations; it uses the shared error fill with a high-contrast foreground. Ordinary confirmations use `primary`.
- When using package-provided dialogs from app code, pass the app theme tokens through the package's public style API where available; do not modify package internals without explicit scope.
- Native permission and operating-system dialogs are excluded because their appearance is controlled by the platform.

### Card surface identity (`AppInsetCard`)
All new and redesigned cards use `AppInsetCard` in `core/widgets/cards/app_inset_card.dart` as the canonical card identity:
- Outer `Container`: `secondaryScaffoldBackgroundColor` with `BorderRadius.circular(AppSize.r16)`.
- Inner `Container`: `margin: EdgeInsets.all(AppSize.p4)` so the outer container edge remains visible around the border, `padding: padding ?? EdgeInsets.all(AppSize.p12)`, `1px` (`AppSize.borderWidth`) border in `dividerColor`, and `ClipRRect` at `AppSize.r16`.
- Never re-implement this double-container inset border manually in a feature widget — pass `padding`, `width`, `height`, `backgroundColor`, or `borderColor` to `AppInsetCard`.

### State view (empty, error, denied, permission)
`AppStateView` in `core/widgets/views/app_state_view.dart` is the only widget for empty, error, permission-rationale, permission-denied and device-guidance states (using named constructors like `AppStateView.empty`, `AppStateView.error`, `AppStateView.notificationPermission`, etc.). Screens and features never build their own or keep separate wrapper files.

**When to use it:**
- A list, screen, sheet or dialog has nothing to show (empty).
- A load or action failed and the user can retry (error).
- A permission or device setting is needed (permission) or was refused (denied).
- Not for loading (use a custom shimmer skeleton per §4) and not for a minor failure (use `AppToast`).

| Parameter | Type | Notes |
|---|---|---|
| `icon` | `IconData` | From `AppIcons`. Required. |
| `title` | `String` | From `AppStrings`. Required. Max two lines, then ellipsis. |
| `message` | `String?` | One short paragraph under the title. |
| `steps` | `List<String>` | Numbered steps. Empty by default. |
| `buttonLabel`, `onPressed` | `String?`, `VoidCallback?` | Pass both or neither. One button only. |
| `variant` | `AppStateVariant` | `screen` (default), `sheet`, `dialog`, `inline`. |
| `fillHeight` | `double?` | `screen` only. Sliver callers pass `remainingPaintExtent` per [`05_scroll.md`](05_scroll.md). |

There is no icon color, tone or custom action parameter. The same layout is used for all four states.

| Variant | Use inside | Icon | Title | Spacing | Button |
|---|---|---|---|---|---|
| `screen` | A page body or `SliverFillRemaining` | 48, above the title | 20 | `p24` sides, `p48` top | Full width, pinned to the bottom |
| `sheet` | `AppBottomSheet` body | 48, above the title | 16 | `p24` | Full width, directly after the steps |
| `dialog` | A dialog surface | 32, beside the title | 16 | `p20` | Full width, directly after the steps |
| `inline` | A card or list area | 32, beside the title | 16 | `p16` | Content width, start-aligned |

`sheet`, `dialog` and `inline` take only the height of their content and never scroll. Only `screen` scrolls, and only when the content does not fit. The surface (sheet background, dialog, card) belongs to the caller.

**Rules:**
- One icon color for every state: `context.color.iconBrand`. Errors and denials are told by the icon and title, not by color.
- Tokens only: `AppSize`, `AppConstants`, `AppTextStyles`, `context.color`. No literal sizes, colors or durations.
- All text from `AppStrings`. Steps are plain sentences, no numbering inside the string.
- Layout is start-aligned and follows the text direction (RTL ready).
- Motion is optional and short. Skip all of it when `context.shouldReduceMotion` is `true`.
- Use the wrapper that matches the intent when one exists; otherwise call `AppStateView` directly.

```dart
// ❌ FORBIDDEN — the shared field already exists
Container(
  padding: EdgeInsets.all(AppSize.p16),
  child: TextField(...),
)

// ✅ CORRECT
AppTextField(controller: controller, hint: AppStrings.emailOrPhone)
```

Write a custom widget **only** after verifying that nothing fits, and when it is
genuinely specific to its screen — a widget used by one screen stays in that
screen's folder as a private class.

---

## 2. Screen anatomy

```
features/{feature}/presentation/views/{name}_view.dart            ← thin shell
features/{feature}/presentation/widgets/{section}_widget.dart     ← one per section
```

- A **view** is a shell: it assembles its sections, wires the state
  (`BlocProvider`) and navigation, and holds no layout of its own.
- Each **section** is its own widget file. Three sections on a screen means three
  files, not one long `build`.
- The shell's scroll container is always `CustomScrollView` — see
  [`01_layout.md`](01_layout.md) §1. A section either returns a sliver
  (`AppSliverList`, `AppSliverGrid`) or a box wrapped in `SliverToBoxAdapter`.
- Views never import other views — go through the router.

```dart
// feedback_issue_view.dart
class FeedbackIssueView extends StatelessWidget {
  const FeedbackIssueView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => sl<FeedbackCubit>(),
    child: const _FeedbackIssueContent(),
  );
}
```

---

## 3. Decomposition — private widget classes, never `_buildX()`

```dart
// ❌ Never
Widget _buildHeader() => Text(...)

// ✅ Always
class _HeaderWidget extends StatelessWidget {
  const _HeaderWidget();
  @override
  Widget build(BuildContext context) => Text(...)
}
```

**Split when:** three or more widgets belong together · a pattern repeats within
the file · you catch yourself reaching for `_buildX()`.

Private classes are `_SomethingWidget`, live in their consumer's file, and are
not exported.

---

## 4. UI states

- Isolate each UI state — **loading, success, empty, error** — in its own
  widget, in the feature's `widgets/` folder.
- **Loading:** build a custom shimmer skeleton matching the exact layout and dimensions of the loaded UI (using `Visibility(visible: false, maintainSize: true, ...)` where height depends on dynamic text, and a single `ShaderMask` sweep animation that stops when `context.shouldReduceMotion` is `true`). Use `AnimatedSwitcher` (`200ms` cross-fade, skipped under `shouldReduceMotion`) when transitioning between state views. Legacy screens may still use `Skeletonizer` until migrated.
- **Error:** `AppStateView.error` for a full-screen failure; `AppToast` for a minor one.
- **Empty:** `AppStateView.empty`.
- Both share one `AppStateView` implementation, so icon, title, message, steps and action stay aligned across every state.
- State classes are sealed — the view switches on the state type and returns the
  matching widget.
- `AppStateView` and `AppToast` bound title/message to `maxTwoLines` + ellipsis
  and scroll inside the viewport instead of growing an unbounded `Column`.

---

## 5. Overflow prevention

```dart
// ❌ unbounded width in a Row → RenderFlex overflow
Row(children: [Icon(...), Text(title)])

// ✅
Row(children: [
  Icon(..., size: AppSize.icon16),
  AppGap.w(AppSize.p8),
  Expanded(
    child: Text(
      title,
      maxLines: AppConstants.maxOneLine,
      overflow: TextOverflow.ellipsis,
    ),
  ),
])
```

| Situation | Rule |
|---|---|
| Primary content (questions, descriptions, messages) | **No `maxLines` limit** |
| Compact badges, buttons, titles | `maxLines: AppConstants.maxOneLine` (or `maxTwoLines`) + `overflow: TextOverflow.ellipsis` |
| `Text` inside a `Row` | wrap in `Expanded` or `Flexible` |
| `Column` inside a `Row` | wrap in `Expanded` or `Flexible` |
| `Row` inside a `Row` | `mainAxisSize: MainAxisSize.min` |
| Unbounded list inside a `Column` | convert the screen to `CustomScrollView` and put `AppSliverList` in `slivers` |
| Height computed from `style.fontSize` | pass it through `MediaQuery.textScalerOf`; thumb labels pass `textScaler` to `TextPainter`, 4+ digit counters use `FittedBox(scaleDown)` |
| Primary reading text | stays unbounded inside a scrollable host — never ellipsized inside a fixed card |

`maxLines` + `overflow` is a safety net for compact UI, **never** a blanket rule
for primary content — primary content must be readable in full. An ellipsis on a
button label is a design failure; the fix is a shorter string (see
[`03_text.md`](03_text.md) §3).

---

## 6. Field anatomy

Every input follows the same three parts. `AppTextField` already owns its hint
style, radius and padding, so a field is never restyled.

| Part | Value |
|---|---|
| Label | `AppTextStyles.font14W700` + `context.color.textPrimary` |
| Label → field gap | `AppGap.h(AppSize.p12)` |
| Field | `AppTextField` |

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      AppStrings.details,
      style: AppTextStyles.font14W700(
        context,
      ).copyWith(color: context.color.textPrimary),
    ),
    AppGap.h(AppSize.p12),
    AppTextField(
      controller: controller,
      hint: AppStrings.writeDetails,
      validator: validateFeedbackIssue,
    ),
  ],
)
```

Validation rules live in `AppValidators` — see
[`../design_system/02_tokens.md`](../design_system/02_tokens.md) §4.

---

## 7. Build & performance discipline

- Prefer `const` constructors everywhere possible.
- **Never** create `TextEditingController`, `AnimationController` or `FocusNode`
  inside `build()`.
- Always `dispose()` controllers, focus nodes, streams and subscriptions.
- Prefer small, composed widgets to shrink the rebuild scope.
- Use `BlocBuilder` / `BlocSelector` on the smallest widget that needs the state
  — not at the top of the tree.
- **Opacity:** avoid the `Opacity` widget for simple elements (text, icons) — use
  a color with the alpha baked in. `Opacity` is for complex subtrees only.
- **Clipping:** round containers with `BoxDecoration(borderRadius)`; `ClipRRect`
  is for images and videos.
- **Lists:** always `AppSliverList` / `AppSliverGrid` inside `CustomScrollView` for
  dynamic or long content, so items are built lazily. `ListView` and `GridView`
  are forbidden — they create a nested viewport and lose laziness when wrapped.
- `RepaintBoundary` around complex, heavy animations.

---

## 8. Comments

Short lowercase comments above a non-obvious subtree — the full rule is in
[`../architecture/03_code_conventions.md`](../architecture/03_code_conventions.md).

---

## 9. Gates

```bash
flutter analyze   # must print: No issues found!
flutter test      # domain and data logic must pass
```

### Pre-submit checklist

- [ ] The core inventory was searched first — nothing was re-implemented
- [ ] The view is a thin shell; each section is its own widget file
- [ ] No `Widget _buildX()` — private widget classes only
- [ ] Private classes are `_SomethingWidget`, in their consumer's file
- [ ] Every state (loading, success, empty, error) has its own widget
- [ ] Primary text is unclipped; `maxLines` used only for compact labels
- [ ] Every `Text` in a `Row` → `Expanded` or `Flexible`
- [ ] Every `Column` in a `Row` → `Expanded` or `Flexible`
- [ ] Inner `Row` in a `Row` → `mainAxisSize: MainAxisSize.min`
- [ ] No controller or heavy object created in `build()`
- [ ] Every controller / focus node / stream is disposed
- [ ] `AppSliverList` / `AppSliverGrid` used for dynamic lists and grids

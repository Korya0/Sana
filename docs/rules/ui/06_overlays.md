# Overlay Inventory and Motion

This inventory covers app-owned and framework-provided overlays in `lib/`.
Files under `packages/` are intentionally outside this inventory and were not
modified.

## Shared identity and motion

Each app-owned overlay type has one implementation or theme owner. Change its
identity there; new call sites should use that owner rather than creating a
separate `Dialog`, route, or popup.

| Overlay type | Identity owner | Shared visual identity |
|---|---|---|
| Dialog | [`AppDialog`](../../lib/core/widgets/overlays/app_dialog.dart) | Themed surface (`secondaryScaffoldBackgroundColor`), `AppSize.r16` corners, `AppSize.p24` horizontal inset only |
| Modal bottom sheet | [`AppBottomSheet`](../../lib/core/widgets/overlays/app_bottom_sheet.dart) | Themed surface (`secondaryScaffoldBackgroundColor`), `AppSize.r24` top corners, shared drag handle and safe-area/keyboard layout |
| Toast | [`AppToast`](../../lib/core/widgets/overlays/app_toast.dart) | One inset-card layout, type-specific status color, shared sizing and placement |
| Time picker | [`AppTimePicker`](../../lib/core/widgets/overlays/app_time_picker.dart) | App color scheme and time-picker component colors |
| Tooltip | [`AppTheme`](../../lib/core/theme/app_theme.dart) | Theme-wide brand surface, text color and corner radius |
| Dropdown popup | [`AppDropdownButton`](../../lib/core/widgets/overlays/app_dropdown_button.dart) | Themed surface, icon/text colors and corner radius |
| Anchored card menu | [`CardActionMenu`](../../lib/features/azkar/presentation/widgets/common/card_action_menu.dart) | Shared inset-card surface, actions, positioning and entrance |

`AppFormSheet` is reusable sheet content, not a separate route or visual
identity. `AppSheetHeader` is shared by sheet and dialog content.

Overlay colors are resolved inside the builder, not captured when the route
opens, so an open overlay follows a live theme switch; live-theme tests pin
this for the sheet and the dialog. Inside the sheet, `AppSheetBody` paints an
`AppSize.r16` surface on `scaffoldBackgroundColor` with `p12` default padding
and `p8` divider spacing.

`AppOverlayMotion` in
[`app_overlay_motion.dart`](../../lib/core/widgets/overlays/app_overlay_motion.dart)
is the source of truth for shared app-owned overlay motion:

| Overlay | Entry | Exit | Motion |
|---|---:|---:|---|
| Dialogs | 200 ms | 150 ms | Material fade/scale route; `easeOutCubic` in and `easeInCubic` out |
| Modal bottom sheets | 300 ms | 200 ms | Material upward sheet transition; same enter/exit curves |
| Toasts | 200 ms | Toast replacement remains immediate | Fade and short vertical slide |
| Anchored card-action menu | 200 ms | Immediate removal | Fade and scale entrance |

Dialog and sheet routes use Flutter's `AnimationStyle`; toast and anchored-menu
transitions use the same curves. These shared transitions become
zero-duration when `context.shouldReduceMotion` is enabled. Tooltip, dropdown and
time-picker appearance is themed centrally, but their route transitions remain
framework-owned.

`AppStateView` keeps its staged state-content entrance, but uses the shared
`easeOutCubic` curve. `QiblaHelpDialog` now uses the common dialog route instead
of a custom `RawDialogRoute`. The Qibla guide's page/illustration transitions
and Tasbeeh card entrance remain content-level animations, not overlay-route
transitions.

`AppOverlayMotion` has exactly four route-level consumers: dialogs, modal
bottom sheets, toasts and the anchored card-action menu. `AppStateView` uses
only the shared `enterCurve` for content entrance. Toasts are non-interactive.

## Inventory

Counts are as of this change; update them whenever a callsite is added or
removed.

### Sheet contract

- `AppBottomSheet.show` is the only sheet entry: `isScrollControlled: true`,
  and the root navigator is used by default.
- Height ceilings come from the viewport, not fixed numbers:
  `AppSize.maxSheetHeight(context)` for the sheet and
  `AppSize.maxSheetBodyHeight(context)` for its body; the keyboard height is
  counted once (`AppSize.keyboardHeight`).
- Results are typed and nullable (`AppBottomSheet.show<T>`), popped once with
  `context.popOnce()`, and read only after a `context.mounted` check.
- Nested sheets are sequential and return `true`; back is intercepted with
  `PopScope`.
- The drag handle is drawn only when `enableDrag` is true; `enableDrag: false` removes both the handle and the gesture.

### Modal bottom sheets

Every app-owned modal sheet enters through
[`AppBottomSheet.show`](../../lib/core/widgets/overlays/app_bottom_sheet.dart),
which applies the shared sheet animation. Its **13** callsites (as of this
change) are:

- Quran microphone-permission guidance:
  [`quran_view.dart`](../../lib/features/quran/presentation/views/quran_view.dart)
  (1)
- Azkar category actions and leave confirmation:
  [`azkar_categories_grid.dart`](../../lib/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_grid.dart)
  (2),
  [`zikr_list_view.dart`](../../lib/features/azkar/presentation/views/zikr_list_view.dart)
  (2)
- Custom azkar actions and target editing:
  [`custom_azkar_form_view.dart`](../../lib/features/azkar/presentation/views/custom_azkar_form_view.dart)
  (1)
- Home azkar options:
  [`azkar_home_options_flow.dart`](../../lib/features/azkar/presentation/utils/azkar_home_options_flow.dart)
  (1)
- Tasbeeh settings and actions:
  [`tasbeeh_view.dart`](../../lib/features/azkar/presentation/views/tasbeeh_view.dart)
  (1),
  [`tasbeeh_actions_flow.dart`](../../lib/features/azkar/presentation/utils/tasbeeh_actions_flow.dart)
  (3),
  [`tasbeeh_item_card.dart`](../../lib/features/azkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart)
  (1),
  [`azkar_settings_flow.dart`](../../lib/features/azkar/presentation/utils/azkar_settings_flow.dart)
  (1)

The reusable form-sheet content is `AppFormSheet`, used by
[`edit_target_count_bottom_sheet.dart`](../../lib/features/azkar/presentation/widgets/custom_azkar_form/edit_target_count_bottom_sheet.dart)
and
[`tasbeeh_item_form_bottom_sheet.dart`](../../lib/features/azkar/presentation/widgets/common/tasbeeh_item_form_bottom_sheet.dart)
(**2** callsites as of this change). These widgets provide sheet content;
`AppBottomSheet` owns the route and its animation.

### Dialogs

- `CustomConfirmationDialog` handles destructive confirmations and unsaved
  changes from
  [`unsaved_changes_guard.dart`](../../lib/features/azkar/presentation/utils/unsaved_changes_guard.dart),
  [`azkar_destructive_action.dart`](../../lib/features/azkar/presentation/utils/azkar_destructive_action.dart),
  [`zikr_list_view.dart`](../../lib/features/azkar/presentation/views/zikr_list_view.dart),
  and
  [`custom_azkar_form_view.dart`](../../lib/features/azkar/presentation/views/custom_azkar_form_view.dart).
- Quran font download uses the package-provided `FontsDownloadWidget` inside
  the app-owned dialog at
  [`quran_view.dart`](../../lib/features/quran/presentation/views/quran_view.dart).
- Qibla help uses
  [`QiblaHelpDialog`](../../lib/features/qibla/presentation/widgets/qibla_help_dialog.dart).
- Quran first-time reading help uses
  [`QuranHelpDialog`](../../lib/features/quran/presentation/widgets/quran_help/quran_help_dialog.dart).

All four are opened through `AppDialog.show`, so they share the app dialog
surface and route animation. The Quran widget is configured through its public
style API; no package files are changed.

### Toasts

All app toasts go through
[`AppToast`](../../lib/core/widgets/overlays/app_toast.dart), which applies a
shared fade-and-slide entrance. Call sites are in:

- [`quran_view.dart`](../../lib/features/quran/presentation/views/quran_view.dart)
- [`zikr_list_view.dart`](../../lib/features/azkar/presentation/views/zikr_list_view.dart)
- [`custom_azkar_form_view.dart`](../../lib/features/azkar/presentation/views/custom_azkar_form_view.dart)
- [`tasbeeh_actions_flow.dart`](../../lib/features/azkar/presentation/utils/tasbeeh_actions_flow.dart)
- [`azkar_destructive_action.dart`](../../lib/features/azkar/presentation/utils/azkar_destructive_action.dart)
- [`tasbeeh_item_card.dart`](../../lib/features/azkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart)
- [`volume_button_count_toggle_tile.dart`](../../lib/features/azkar/presentation/widgets/common/volume_button_count_toggle_tile.dart)
- [`font_size_section.dart`](../../lib/features/azkar/presentation/widgets/common/font_size_section.dart)
- [`azkar_tasbeeh_settings_section.dart`](../../lib/features/azkar/presentation/widgets/common/azkar_tasbeeh_settings_section.dart)
- [`azkar_tasbeeh_settings_bottom_sheet.dart`](../../lib/features/azkar/presentation/widgets/common/azkar_tasbeeh_settings_bottom_sheet.dart)
- [`haptic_feedback_toggle_tile.dart`](../../lib/features/azkar/presentation/widgets/common/haptic_feedback_toggle_tile.dart)
- [`clipboard_copy.dart`](../../lib/core/services/clipboard/clipboard_copy.dart)
- [`azkar_categories_grid.dart`](../../lib/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_grid.dart)

Replacing an active toast still dismisses it immediately, preserving the
existing no-overlap behavior.

One toast at a time, top-center: `2 s` lifetime, identical messages debounced
for `2 s`, max width `AppSize.contentMaxWidth` (`640`), and no `SnackBar`.
Toasts are non-interactive.

### Anchored and framework overlays

- The Azkar/Tasbeeh contextual action menu uses `OverlayEntry` through
  [`CardActionMenu`](../../lib/features/azkar/presentation/widgets/common/card_action_menu.dart),
  called from
  [`zikr_form_item_tile.dart`](../../lib/features/azkar/presentation/widgets/custom_azkar_form/zikr_form_item_tile.dart)
  (**1** callsite as of this change). It uses the shared short fade-scale
  entrance and closes immediately on outside tap or action. The menu is sized
  `w140 × h88`, opens with a `p4` gap from its anchor and a `p8` screen margin,
  prefers the RTL corner first, and clamps into the screen when no corner fits.
  Each menu row is a `h30` pressable with `p6` horizontal padding, an `icon20`
  slot holding an `icon16`, a `p6` gap and one-line text. Its `OverlayEntry`
  uses a transparent `Material`, inserts the barrier first, is inserted with
  `Overlay.of(context)`, and is removed on close and in `dispose`.
- `AppTimePicker` wraps Flutter's `showTimePicker`; it is used by
  [`azkar_reminder_form_sheet.dart`](../../lib/features/azkar/presentation/widgets/common/azkar_reminder_form_sheet.dart).
  The wrapper is thin and themes the picker inside its builder; the picker
  retains Flutter's built-in dialog transition.
- Tooltips are provided by `Tooltip` in
  [`app_icon_button.dart`](../../lib/core/widgets/buttons/app_icon_button.dart)
  and
  [`zikr_badge.dart`](../../lib/features/azkar/presentation/widgets/common/zikr_badge.dart).
  Both inherit the shared tooltip identity from `AppTheme`. `Tooltip` is the
  accessible label for the icon button and is excluded from the child
  semantics; the badge tooltip is non-interactive.
- The theme selector in
  [`settings_view.dart`](../../lib/core/widgets/views/settings_view.dart)
  uses `AppDropdownButton`, a thin wrapper that applies the shared dropdown
  identity around the framework dropdown.
- Native permission prompts are controlled by Android/iOS and are not app-owned
  routes; app guidance after a permission result uses the sheet or dialog
  entries listed above.

Tooltips, the dropdown, and the time picker keep their framework-provided
transitions. Their appearance remains controlled by the app theme or dedicated
wrapper, while dialogs and bottom sheets also expose shared route-motion
controls.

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
| Dialog | [`AppDialog`](../../lib/core/widgets/overlays/app_dialog.dart) | Themed surface, `AppSize.r16` corners, `AppSize.p24` horizontal inset |
| Modal bottom sheet | [`AppBottomSheet`](../../lib/core/widgets/overlays/app_bottom_sheet.dart) | Themed surface, `AppSize.r24` top corners, shared drag handle and safe-area/keyboard layout |
| Toast | [`AppToast`](../../lib/core/widgets/overlays/app_toast.dart) | One inset-card layout, type-specific status color, shared sizing and placement |
| Time picker | [`AppTimePicker`](../../lib/core/widgets/overlays/app_time_picker.dart) | App color scheme and time-picker component colors |
| Tooltip | [`AppTheme`](../../lib/core/theme/app_theme.dart) | Theme-wide brand surface, text color and corner radius |
| Dropdown popup | [`AppDropdownButton`](../../lib/core/widgets/overlays/app_dropdown_button.dart) | Themed surface, icon/text colors and corner radius |
| Anchored card menu | [`CardActionMenu`](../../lib/features/azkar/presentation/widgets/common/card_action_menu.dart) | Shared inset-card surface, actions, positioning and entrance |

`AppFormSheet` is reusable sheet content, not a separate route or visual
identity. `AppSheetHeader` is shared by sheet and dialog content.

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

## Inventory

### Modal bottom sheets

Every app-owned modal sheet enters through
[`AppBottomSheet.show`](../../lib/core/widgets/overlays/app_bottom_sheet.dart),
which applies the shared sheet animation. Its 14 callsites are:

- Quran microphone-permission guidance:
  [`quran_view.dart`](../../lib/features/quran/presentation/views/quran_view.dart)
- Azkar category actions and leave confirmation:
  [`azkar_categories_grid.dart`](../../lib/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_grid.dart),
  [`zikr_list_view.dart`](../../lib/features/azkar/presentation/views/zikr_list_view.dart)
- Custom azkar actions and target editing:
  [`custom_azkar_form_view.dart`](../../lib/features/azkar/presentation/views/custom_azkar_form_view.dart)
- Home azkar options:
  [`azkar_home_options_flow.dart`](../../lib/features/azkar/presentation/utils/azkar_home_options_flow.dart)
- Tasbeeh settings and actions:
  [`tasbeeh_view.dart`](../../lib/features/azkar/presentation/views/tasbeeh_view.dart),
  [`tasbeeh_actions_flow.dart`](../../lib/features/azkar/presentation/utils/tasbeeh_actions_flow.dart),
  [`tasbeeh_item_card.dart`](../../lib/features/azkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart),
  [`azkar_settings_flow.dart`](../../lib/features/azkar/presentation/utils/azkar_settings_flow.dart)

The reusable form-sheet content is `AppFormSheet`, used by
[`zikr_form_bottom_sheet.dart`](../../lib/features/azkar/presentation/widgets/custom_azkar_form/zikr_form_bottom_sheet.dart),
[`edit_target_count_bottom_sheet.dart`](../../lib/features/azkar/presentation/widgets/custom_azkar_form/edit_target_count_bottom_sheet.dart),
and
[`tasbeeh_item_form_bottom_sheet.dart`](../../lib/features/azkar/presentation/widgets/common/tasbeeh_item_form_bottom_sheet.dart).
These widgets provide sheet content; `AppBottomSheet` owns the route and its
animation.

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

All three are opened through `AppDialog.show`, so they share the app dialog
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

### Anchored and framework overlays

- The Azkar/Tasbeeh contextual action menu uses `OverlayEntry` through
  [`CardActionMenu`](../../lib/features/azkar/presentation/widgets/common/card_action_menu.dart),
  called from
  [`zikr_actions_row.dart`](../../lib/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_actions_row.dart),
  [`zikr_form_item_tile.dart`](../../lib/features/azkar/presentation/widgets/custom_azkar_form/zikr_form_item_tile.dart),
  and
  [`tasbeeh_item_card.dart`](../../lib/features/azkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart).
  It uses the shared short fade-scale entrance and closes immediately on
  outside tap or action.
- `AppTimePicker` wraps Flutter's `showTimePicker`; it is used by
  [`azkar_reminder_form_sheet.dart`](../../lib/features/azkar/presentation/widgets/common/azkar_reminder_form_sheet.dart).
  The picker retains Flutter's built-in dialog transition while the wrapper
  applies app colors.
- Tooltips are provided by `Tooltip` in
  [`app_icon_button.dart`](../../lib/core/widgets/buttons/app_icon_button.dart)
  and
  [`zikr_badge.dart`](../../lib/features/azkar/presentation/widgets/common/zikr_badge.dart).
  Both inherit the shared tooltip identity from `AppTheme`.
- The theme selector in
  [`settings_view.dart`](../../lib/core/widgets/views/settings_view.dart)
  uses `AppDropdownButton`, which applies the shared dropdown identity.
- Native permission prompts are controlled by Android/iOS and are not app-owned
  routes; app guidance after a permission result uses the sheet or dialog
  entries listed above.

Tooltips, the dropdown, and the time picker keep their framework-provided
transitions. Their appearance remains controlled by the app theme or dedicated
wrapper, while dialogs and bottom sheets also expose shared route-motion
controls.

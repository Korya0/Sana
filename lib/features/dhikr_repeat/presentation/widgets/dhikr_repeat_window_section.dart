import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/app_selection_mark.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_time.dart';

// The approved render draws the period rows 60 dp tall with 10 dp between
// them; both are built from tokens so they still scale with the screen.
final double _rowHeight = AppSize.h56 + AppSize.p4;
final double _rowGap = AppSize.p8 + AppSize.p2;

/// The chosen row's fill: the render mutes the brand gold in dark and keeps
/// the brand green in light. No shared token carries the muted gold and the
/// design system is not the place to add one, so it lives in this feature.
Color _selectedFill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF7B6620)
    : context.color.surfaceBrand;

/// The render fills the mark with the brand gold on the muted fill. In light
/// mode our fill is the brand green itself, so the circle takes a light lift
/// of the same green to stay visible; the shape and size are the render's.
Color _markFill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? context.color.primary
    : Color.alphaBlend(
        AppColorsCommon.white.withValues(alpha: 0.14),
        _selectedFill(context),
      );

class DhikrRepeatWindowSection extends StatelessWidget {
  const DhikrRepeatWindowSection({
    required this.settings,
    required this.onWindowChanged,
    required this.onCustomStartChanged,
    required this.onCustomEndChanged,
    super.key,
  });

  final DhikrRepeatSettingsEntity settings;
  final ValueChanged<DhikrRepeatWindow> onWindowChanged;
  final ValueChanged<int> onCustomStartChanged;
  final ValueChanged<int> onCustomEndChanged;

  // Opens the picker and reports the chosen minute of the day
  Future<void> _pick(
    BuildContext context, {
    required int current,
    required ValueChanged<int> onChanged,
  }) async {
    final picked = await AppTimePicker.show(
      context,
      initialTime: DhikrRepeatTime.toTimeOfDay(current),
    );
    if (picked == null) return;
    onChanged(picked.hour * Duration.minutesPerHour + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final isCustom = settings.window == DhikrRepeatWindow.custom;
    final start = DhikrRepeatTime.label(context, settings.customStartMinute);
    final end = DhikrRepeatTime.label(context, settings.customEndMinute);

    return Column(
      children: [
        AppSectionHeader(
          title: AppStrings.dhikrRepeatWindowSection,
          showAccent: false,
          titleStyle: AppTextStyles.font16W700Brand(context),
        ),
        AppGap.h(AppSize.p8),
        _WindowOption(
          label: AppStrings.dhikrRepeatWindowAllDay,
          isSelected: settings.window == DhikrRepeatWindow.allDay,
          onPressed: () => onWindowChanged(DhikrRepeatWindow.allDay),
        ),
        AppGap.h(_rowGap),
        _WindowOption(
          label: AppStrings.dhikrRepeatWindowTenToTen,
          isSelected: settings.window == DhikrRepeatWindow.tenToTen,
          onPressed: () => onWindowChanged(DhikrRepeatWindow.tenToTen),
        ),
        AppGap.h(_rowGap),

        // The chosen range sits inside the row itself
        _WindowOption(
          label: AppStrings.dhikrRepeatWindowCustom,
          subtitle: isCustom
              ? AppStrings.dhikrRepeatCustomSummary(start, end)
              : null,
          isSelected: isCustom,
          onPressed: () => onWindowChanged(DhikrRepeatWindow.custom),
        ),

        // The two times open under the custom choice only
        AnimatedSize(
          duration: context.shouldReduceMotion
              ? Duration.zero
              : AppDurations.ms220,
          curve: Curves.easeOutCubic,
          alignment: AlignmentDirectional.topCenter,
          child: isCustom
              ? Padding(
                  padding: EdgeInsets.only(top: AppSize.p6),
                  child: Column(
                    children: [
                      _TimeRow(
                        label: AppStrings.dhikrRepeatStartTime,
                        value: start,
                        onPressed: () => unawaited(
                          _pick(
                            context,
                            current: settings.customStartMinute,
                            onChanged: onCustomStartChanged,
                          ),
                        ),
                      ),
                      AppGap.h(AppSize.p6),
                      _TimeRow(
                        label: AppStrings.dhikrRepeatEndTime,
                        value: end,
                        onPressed: () => unawaited(
                          _pick(
                            context,
                            current: settings.customEndMinute,
                            onChanged: onCustomEndChanged,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _WindowOption extends StatelessWidget {
  const _WindowOption({
    required this.label,
    required this.isSelected,
    required this.onPressed,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final hasSubtitle = subtitle != null;

    return Semantics(
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: AppPressable(
        onPressed: onPressed,
        semanticLabel: label,
        semanticValue: subtitle,
        excludeChildSemantics: true,
        child: Container(
          constraints: BoxConstraints(minHeight: _rowHeight),
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p12,
            vertical: hasSubtitle ? AppSize.p8 : AppSize.p2,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? _selectedFill(context)
                : colors.secondaryScaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(AppSize.r16),
            border: Border.all(
              width: AppSize.borderWidth,
              color: isSelected ? colors.borderBrand : colors.dividerColor,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: AppConstants.maxOneLine,
                      overflow: TextOverflow.ellipsis,
                      style: isSelected
                          ? AppTextStyles.font12W700OnPrimary(context)
                          : AppTextStyles.font13W700Primary(context),
                    ),
                    if (subtitle != null) ...[
                      AppGap.h(AppSize.p2),
                      Text(
                        subtitle!,
                        maxLines: AppConstants.maxOneLine,
                        overflow: TextOverflow.ellipsis,
                        style: isSelected
                            ? AppTextStyles.font11W700OnPrimary(context)
                            : AppTextStyles.font12W500Secondary(context),
                      ),
                    ],
                  ],
                ),
              ),
              // Only the chosen row carries a mark, at the row's far edge as
              // the render draws it
              if (isSelected) ...[
                AppGap.w(AppSize.p8),
                AppSelectionMark(
                  isSelected: true,
                  style: AppSelectionMarkStyle.tinted,
                  selectedColor: _markFill(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onPressed,
    semanticLabel: label,
    semanticValue: value,
    excludeChildSemantics: true,
    child: Container(
      height: AppSize.h48,
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      decoration: BoxDecoration(
        color: context.color.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r16),
        border: Border.all(
          width: AppSize.borderWidth,
          color: context.color.dividerColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.clock,
            size: AppSize.icon16,
            color: context.color.iconSecondary,
          ),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Text(
              label,
              maxLines: AppConstants.maxOneLine,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ),
          AppGap.w(AppSize.p8),
          Flexible(
            child: Text(
              value,
              maxLines: AppConstants.maxOneLine,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font13W700Primary(context),
            ),
          ),
        ],
      ),
    ),
  );
}

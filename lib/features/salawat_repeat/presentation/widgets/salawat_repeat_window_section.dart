import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/app_selection_mark.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_time.dart';

class SalawatRepeatWindowSection extends StatelessWidget {
  const SalawatRepeatWindowSection({
    required this.settings,
    required this.onAllDayPressed,
    required this.onTenToTenPressed,
    required this.onCustomPressed,
    required this.onStartPressed,
    required this.onEndPressed,
    super.key,
  });

  final SalawatRepeatSettingsEntity settings;
  final VoidCallback onAllDayPressed;
  final VoidCallback onTenToTenPressed;
  final VoidCallback onCustomPressed;
  final VoidCallback onStartPressed;
  final VoidCallback onEndPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppSectionHeader(title: AppStrings.salawatRepeatWindowSection),
      AppGap.h(AppSize.p8),

      // All day
      _WindowChoice(
        label: AppStrings.salawatRepeatWindowAllDay,
        isSelected: settings.window == SalawatRepeatWindow.allDay,
        onPressed: onAllDayPressed,
      ),
      AppGap.h(AppSize.p12),

      // 10:00 to 22:00
      _WindowChoice(
        label: AppStrings.salawatRepeatWindowTenToTen,
        isSelected: settings.window == SalawatRepeatWindow.tenToTen,
        onPressed: onTenToTenPressed,
      ),
      AppGap.h(AppSize.p12),

      // Custom time, with its from / to rows inside the same card
      _CustomWindowCard(
        settings: settings,
        onPressed: onCustomPressed,
        onStartPressed: onStartPressed,
        onEndPressed: onEndPressed,
      ),
    ],
  );
}

class _CustomWindowCard extends StatelessWidget {
  const _CustomWindowCard({
    required this.settings,
    required this.onPressed,
    required this.onStartPressed,
    required this.onEndPressed,
  });

  final SalawatRepeatSettingsEntity settings;
  final VoidCallback onPressed;
  final VoidCallback onStartPressed;
  final VoidCallback onEndPressed;

  @override
  Widget build(BuildContext context) {
    final isCustom = settings.window == SalawatRepeatWindow.custom;
    final colors = context.color;

    return AppInsetCard(
      color: isCustom ? colors.primary : null,
      borderColor: isCustom ? colors.borderBrand : null,
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p12,
        vertical: isCustom ? AppSize.p12 : AppSize.p2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            selected: isCustom,
            inMutuallyExclusiveGroup: true,
            child: AppPressable(
              onPressed: onPressed,
              semanticLabel: AppStrings.salawatRepeatWindowCustom,
              excludeChildSemantics: true,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.salawatRepeatWindowCustom,
                      maxLines: AppConstants.maxOneLine,
                      overflow: TextOverflow.ellipsis,
                      style: isCustom
                          ? AppTextStyles.font12W700OnPrimary(context)
                          : AppTextStyles.font13W700Primary(context),
                    ),
                  ),
                  AppGap.w(AppSize.p8),
                  AppSelectionMark(isSelected: isCustom),
                ],
              ),
            ),
          ),

          // From / to times
          if (isCustom) ...[
            AppGap.h(AppSize.p12),
            _TimePair(
              startValue: SalawatRepeatTime.label(
                context,
                settings.customStartMinute,
              ),
              endValue: SalawatRepeatTime.label(
                context,
                settings.customEndMinute,
              ),
              onStartPressed: onStartPressed,
              onEndPressed: onEndPressed,
            ),
            if (settings.customStartMinute == settings.customEndMinute) ...[
              AppGap.h(AppSize.p8),
              Text(
                AppStrings.salawatRepeatCustomWindowInvalid,
                style: AppTextStyles.font12W700Error(context),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TimePair extends StatelessWidget {
  const _TimePair({
    required this.startValue,
    required this.endValue,
    required this.onStartPressed,
    required this.onEndPressed,
  });

  final String startValue;
  final String endValue;
  final VoidCallback onStartPressed;
  final VoidCallback onEndPressed;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: _TimeRow(
          label: AppStrings.salawatRepeatStartTime,
          value: startValue,
          onPressed: onStartPressed,
        ),
      ),
      AppGap.w(AppSize.p12),
      Expanded(
        child: _TimeRow(
          label: AppStrings.salawatRepeatEndTime,
          value: endValue,
          onPressed: onEndPressed,
        ),
      ),
    ],
  );
}

class _WindowChoice extends StatelessWidget {
  const _WindowChoice({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    inMutuallyExclusiveGroup: true,
    child: AppPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      child: AppInsetCard(
        color: isSelected ? context.color.primary : null,
        borderColor: isSelected ? context.color.borderBrand : null,
        padding: EdgeInsets.symmetric(
          horizontal: AppSize.p12,
          vertical: AppSize.p2,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: isSelected
                    ? AppTextStyles.font12W700OnPrimary(context)
                    : AppTextStyles.font13W700Primary(context),
              ),
            ),
            AppGap.w(AppSize.p8),
            AppSelectionMark(isSelected: isSelected),
          ],
        ),
      ),
    ),
  );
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
    child: AppInsetCard(
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: Row(
        children: [
          Icon(AppIcons.clock, size: AppSize.icon16),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Text(
              label,
              maxLines: AppConstants.maxOneLine,
              overflow: TextOverflow.ellipsis,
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

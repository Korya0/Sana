import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_action_toolbar_divider.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_counter_stepper.dart';

class SalawatRepeatReminderCard extends StatelessWidget {
  const SalawatRepeatReminderCard({
    required this.settings,
    required this.onToggled,
    required this.onIntervalChanged,
    super.key,
  });

  final SalawatRepeatSettingsEntity settings;
  final ValueChanged<bool> onToggled;
  final ValueChanged<int> onIntervalChanged;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: double.infinity,
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSize.p12,
            end: AppSize.p12,
            top: AppSize.p12,
            bottom: AppSize.p8,
          ),
          child: _SwitchRow(
            isEnabled: settings.isEnabled,
            onToggled: onToggled,
          ),
        ),
        const AppActionToolbarDivider(direction: Axis.vertical),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSize.p12,
            end: AppSize.p12,
            top: AppSize.p8,
            bottom: AppSize.p12,
          ),
          child: _IntervalRow(
            minutes: settings.intervalMinutes,
            onIntervalChanged: onIntervalChanged,
          ),
        ),
      ],
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.isEnabled, required this.onToggled});

  final bool isEnabled;
  final ValueChanged<bool> onToggled;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        fit: FlexFit.loose,
        child: Text(
          AppStrings.salawatRepeatEnableTitle,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
      Semantics(
        label: AppStrings.salawatRepeatToggleLabel,
        child: Switch(
          value: isEnabled,
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColorsCommon.white
                : context.color.iconSecondary,
          ),
          onChanged: onToggled,
        ),
      ),
    ],
  );
}

class _IntervalRow extends StatelessWidget {
  const _IntervalRow({
    required this.minutes,
    required this.onIntervalChanged,
  });

  final int minutes;
  final ValueChanged<int> onIntervalChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        fit: FlexFit.loose,
        child: Text(
          AppStrings.salawatRepeatIntervalTitle,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
      SizedBox(
        width: AppSize.w150,
        child: SalawatRepeatCounterStepper(
          value: minutes,
          onIncrement: minutes < SalawatRepeatConstants.intervalMaxMinutes
              ? () => onIntervalChanged(
                  minutes + SalawatRepeatConstants.intervalStepMinutes,
                )
              : null,
          onDecrement: minutes > SalawatRepeatConstants.intervalMinMinutes
              ? () => onIntervalChanged(
                  minutes - SalawatRepeatConstants.intervalStepMinutes,
                )
              : null,
        ),
      ),
    ],
  );
}

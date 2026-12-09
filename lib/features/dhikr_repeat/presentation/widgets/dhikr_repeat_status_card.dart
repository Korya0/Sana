import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

class DhikrRepeatStatusCard extends StatelessWidget {
  const DhikrRepeatStatusCard({
    required this.isEnabled,
    required this.statusText,
    required this.onToggle,
    super.key,
  });

  final bool isEnabled;
  final String statusText;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    // The toggle's 48 dp tap target sets the row height, so the vertical
    // padding is what brings the card to the render's 78 dp
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p16,
      vertical: AppSize.p12,
    ),
    child: Row(
      children: [
        // Title and its status line, read together at the card's start
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.dhikrRepeatEnableTitle,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
              AppGap.h(AppSize.p2),
              Text(
                statusText,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),

        // Toggle
        Semantics(
          label: AppStrings.dhikrRepeatToggleLabel,
          child: Switch(
            value: isEnabled,
            // A white knob on the on state keeps the control readable on the
            // brand track; the off state needs a knob the track cannot
            // swallow, the way the board draws it
            thumbColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColorsCommon.white
                  : context.color.iconSecondary,
            ),
            onChanged: onToggle,
          ),
        ),
      ],
    ),
  );
}

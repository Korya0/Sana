import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

class DhikrRepeatStatusCard extends StatelessWidget {
  const DhikrRepeatStatusCard({
    required this.isEnabled,
    required this.canToggle,
    required this.statusText,
    required this.onToggle,
    super.key,
  });

  final bool isEnabled;
  final bool canToggle;
  final String statusText;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p12,
      vertical: AppSize.p6,
    ),
    child: Column(
      children: [
        Row(
          children: [
            // Title
            Expanded(
              child: Text(
                AppStrings.dhikrRepeatTitle,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
            ),
            AppGap.w(AppSize.p8),

            // Toggle
            Semantics(
              label: AppStrings.dhikrRepeatToggleLabel,
              child: Switch(
                value: isEnabled,
                // A white knob on the on state keeps the control readable on
                // the brand track; the off state keeps the theme's own thumb
                thumbColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? AppColorsCommon.white
                      : null,
                ),
                activeThumbColor: context.color.primary,
                onChanged: canToggle || isEnabled ? onToggle : null,
              ),
            ),
          ],
        ),
        AppGap.h(AppSize.p2),
        const AppDivider(),
        AppGap.h(AppSize.p4),

        // Status line
        Row(
          children: [
            Container(
              width: AppSize.p6,
              height: AppSize.p6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isEnabled
                    ? context.color.primary
                    : context.color.iconSecondary,
              ),
            ),
            AppGap.w(AppSize.p6),
            Expanded(
              child: Text(
                statusText,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

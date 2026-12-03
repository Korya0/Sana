import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class ZakatSwitchRow extends StatelessWidget {
  const ZakatSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppSize.r12),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSize.p4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  if (subtitle != null) ...[
                    AppGap.h(AppSize.p4),
                    Text(
                      subtitle!,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                  ],
                ],
              ),
            ),
            AppGap.w(AppSize.p12),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: context.color.actionPrimary,
              activeTrackColor: context.color.actionPrimary.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

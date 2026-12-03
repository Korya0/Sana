import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';

class ZakatItemTile extends StatelessWidget {
  const ZakatItemTile({
    required this.title,
    required this.value,
    required this.isActive,
    required this.onTap,
    super.key,
  });

  final String title;
  final String? value;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayValue = (value == null || value!.isEmpty)
        ? AppStrings.zakatAdd
        : value!;
    final isAdd = value == null || value!.isEmpty;
    final backgroundColor = isActive ? context.color.surfaceSelected : null;

    return AppSectionCard(
      padding: EdgeInsets.zero,
      backgroundColor: backgroundColor,
      child: AppPressable(
        onPressed: onTap,
        semanticLabel: '$title $displayValue',
        child: Padding(
          padding: EdgeInsets.all(AppSize.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
              AppGap.h(AppSize.p8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  displayValue,
                  textDirection: isAdd ? null : TextDirection.ltr,
                  maxLines: 1,
                  style: isAdd
                      ? AppTextStyles.font12W500Secondary(context)
                      : AppTextStyles.font14W700Brand(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
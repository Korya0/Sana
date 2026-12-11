import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/app_section_card.dart';

class SettingsQiblaSection extends StatelessWidget {
  const SettingsQiblaSection({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: AppSectionCard(
      child: AppPressable(
        onPressed: onTap,
        semanticLabel: AppStrings.qiblaHeader,
        excludeChildSemantics: true,
        child: Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.qiblaHeader,
                style: AppTextStyles.font14W700Primary(context),
              ),
            ),
            Icon(
              AppIcons.compass,
              size: AppSize.icon24,
              color: context.color.iconNeutral,
            ),
          ],
        ),
      ),
    ),
  );
}

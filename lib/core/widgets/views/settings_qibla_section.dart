import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';

class SettingsQiblaSection extends StatelessWidget {
  const SettingsQiblaSection({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: AppSectionCard(
      padding: EdgeInsets.zero,
      child: AppPressable(
        onPressed: () => context.push(AppRoutes.qiblaView),
        semanticLabel: AppStrings.qiblaHeader,
        excludeChildSemantics: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p16,
            vertical: AppSize.p12,
          ),
          child: Row(
            children: [
              const Expanded(child: Text(AppStrings.qiblaHeader)),
              Icon(
                AppIcons.compass,
                size: AppSize.icon24,
                color: context.color.iconNeutral,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

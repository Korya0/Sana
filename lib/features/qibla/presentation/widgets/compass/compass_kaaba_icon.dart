import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';

class CompassKaabaIcon extends StatelessWidget {
  const CompassKaabaIcon({super.key});

  static const _borderFactor = 2.0;

  @override
  Widget build(BuildContext context) {
    final color = context.color.iconBrand;

    return Container(
      width: AppSize.qiblaKaabaIconSize,
      height: AppSize.qiblaKaabaIconSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.color.secondaryScaffoldBackgroundColor,
        border: Border.all(
          color: color,
          width: AppSize.borderWidth * _borderFactor,
        ),
      ),
      child: Center(
        child: Icon(
          AppIcons.kaaba,
          size: AppSize.icon24,
          color: color,
        ),
      ),
    );
  }
}

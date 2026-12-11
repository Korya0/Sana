import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';

class AppActionToolbarDivider extends StatelessWidget {
  const AppActionToolbarDivider({required this.direction, super.key});

  final Axis direction;

  @override
  Widget build(BuildContext context) => Container(
    width: direction == Axis.horizontal
        ? AppSize.dividerThickness
        : double.infinity,
    height: direction == Axis.horizontal
        ? AppSize.h30
        : AppSize.dividerThickness,
    margin: direction == Axis.horizontal
        ? EdgeInsets.symmetric(horizontal: AppSize.p4)
        : EdgeInsets.symmetric(vertical: AppSize.p4),
    color: context.color.dividerColor,
  );
}

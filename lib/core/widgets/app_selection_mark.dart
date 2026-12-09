import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';

/// The round mark on a selectable row: a filled check when the row is chosen,
/// an empty circle when it is not.
class AppSelectionMark extends StatelessWidget {
  const AppSelectionMark({required this.isSelected, super.key});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      return Icon(
        AppIcons.checkCircle,
        size: AppSize.icon20,
        color: context.color.textOnPrimary,
      );
    }
    return Container(
      width: AppSize.icon20,
      height: AppSize.icon20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          width: AppSize.borderWidth,
          color: context.color.iconSecondary,
        ),
      ),
    );
  }
}

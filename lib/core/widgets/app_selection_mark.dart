import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';

/// How the mark of a chosen row is drawn.
enum AppSelectionMarkStyle {
  /// A check glyph in the on-brand colour. The default.
  glyph,

  /// A small circle filled with the mark colour and a dark check inside it,
  /// for a chosen row that carries a brand fill, the way the approved render
  /// draws it.
  tinted,
}

/// The round mark on a selectable row: a filled check when the row is chosen,
/// an empty circle when it is not.
class AppSelectionMark extends StatelessWidget {
  const AppSelectionMark({
    required this.isSelected,
    super.key,
    this.style = AppSelectionMarkStyle.glyph,
    this.selectedColor,
    this.unselectedColor,
  });

  final bool isSelected;
  final AppSelectionMarkStyle style;

  /// Colour of the check. Defaults to the colour that reads on a brand
  /// surface; for [AppSelectionMarkStyle.tinted] it is the circle's fill and
  /// defaults to the brand colour.
  final Color? selectedColor;

  /// Colour of the empty circle. Defaults to the secondary icon colour.
  final Color? unselectedColor;

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      // A small circle with the fixed dark check inside it, 18 dp across with
      // an AppSize.icon12 tick, the size the approved render draws
      if (style == AppSelectionMarkStyle.tinted) {
        return Container(
          width: AppSize.icon20 - AppSize.p2,
          height: AppSize.icon20 - AppSize.p2,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selectedColor ?? context.color.primary,
          ),
          child: Icon(
            AppIcons.check,
            size: AppSize.icon12,
            color: AppColorsCommon.black,
          ),
        );
      }
      return Icon(
        AppIcons.checkCircle,
        size: AppSize.icon20,
        color: selectedColor ?? context.color.textOnPrimary,
      );
    }
    return Container(
      width: AppSize.icon20,
      height: AppSize.icon20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          width: AppSize.borderWidth,
          color: unselectedColor ?? context.color.iconSecondary,
        ),
      ),
    );
  }
}

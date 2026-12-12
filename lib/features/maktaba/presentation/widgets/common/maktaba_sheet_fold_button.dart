import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';

/// The «طي» control every sheet opens with: it folds the sheet away.
class MaktabaSheetFoldButton extends StatelessWidget {
  const MaktabaSheetFoldButton({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsetsDirectional.only(start: AppSize.p4),
      child: AppTextButton(
        label: AppStrings.maktabaCollapse,
        textStyle: AppTextStyles.font14W700Brand(context),
        onPressed: context.popOnce,
      ),
    ),
  );
}

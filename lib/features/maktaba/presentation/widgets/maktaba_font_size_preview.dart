import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';

// Preview at the selected size
class MaktabaFontSizePreview extends StatelessWidget {
  const MaktabaFontSizePreview({required this.fontSize, super.key});

  final double fontSize;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    alignment: Alignment.center,
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p8,
      vertical: AppSize.p8,
    ),
    decoration: BoxDecoration(
      border: Border.all(
        color: context.color.dividerColor,
        width: AppSize.borderWidth,
      ),
      borderRadius: BorderRadius.circular(AppSize.r12),
    ),
    child: Text(
      AppStrings.maktabaFontSizePreview,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: AppTextStyles.font16W500Primary(
        context,
      ).copyWith(fontSize: fontSize),
    ),
  );
}

// Small/large end labels under the slider.
class MaktabaFontSizeRangeLabels extends StatelessWidget {
  const MaktabaFontSizeRangeLabels({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          AppStrings.fontSmall,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font12W500Secondary(context),
        ),
      ),
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            AppStrings.fontLarge,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ),
    ],
  );
}

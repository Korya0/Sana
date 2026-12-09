import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class MaktabaBookDetailsSavedState extends StatelessWidget {
  const MaktabaBookDetailsSavedState({required this.isDownloaded, super.key});

  final bool isDownloaded;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p16,
    ),
    sliver: SliverToBoxAdapter(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isDownloaded ? AppIcons.checkCircle : AppIcons.maktabaDownload,
            size: AppSize.icon20,
            color: isDownloaded
                ? context.color.textBrand
                : context.color.iconSecondary,
          ),
          AppGap.w(AppSize.p8),
          Flexible(
            child: Text(
              isDownloaded
                  ? AppStrings.maktabaSavedOnDevice
                  : AppStrings.maktabaNotSaved,
              style: isDownloaded
                  ? AppTextStyles.font12W700Brand(context)
                  : AppTextStyles.font12W500Secondary(context),
            ),
          ),
        ],
      ),
    ),
  );
}

// Failure of the last download/delete
class MaktabaBookDetailsErrorText extends StatelessWidget {
  const MaktabaBookDetailsErrorText({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p8,
    ),
    sliver: SliverToBoxAdapter(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: AppTextStyles.font12W500Error(context),
      ),
    ),
  );
}

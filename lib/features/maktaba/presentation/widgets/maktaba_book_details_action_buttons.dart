import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/buttons/app_secondary_button.dart';

class MaktabaBookDetailsActionButtons extends StatelessWidget {
  const MaktabaBookDetailsActionButtons({
    required this.hasReadingPosition,
    required this.isBusy,
    required this.isDownloaded,
    required this.onRead,
    required this.onDownload,
    required this.onDelete,
    super.key,
  });

  final bool hasReadingPosition;
  final bool isBusy;
  final bool isDownloaded;
  final VoidCallback onRead;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p16,
    ),
    sliver: SliverToBoxAdapter(
      child: Column(
        children: [
          AppPrimaryButton(
            label: hasReadingPosition
                ? AppStrings.maktabaContinueReading
                : AppStrings.maktabaRead,
            expand: true,
            onPressed: isBusy ? null : onRead,
          ),
          AppGap.h(AppSize.p12),
          if (isBusy)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: AppSize.icon20,
                  height: AppSize.icon20,
                  child: CircularProgressIndicator(
                    strokeWidth: AppSize.progressStrokeWidth,
                  ),
                ),
                AppGap.w(AppSize.p8),
                Text(
                  AppStrings.maktabaDownloading,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ],
            )
          else if (isDownloaded)
            AppSecondaryButton(
              label: AppStrings.maktabaDeleteDownload,
              expand: true,
              onPressed: onDelete,
            )
          else
            AppSecondaryButton(
              label: AppStrings.maktabaDownload,
              expand: true,
              onPressed: onDownload,
            ),
          AppGap.h(AppSize.sbp),
        ],
      ),
    ),
  );
}

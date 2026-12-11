import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_secondary_button.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

class CustomConfirmationDialog {
  const CustomConfirmationDialog._();

  // Confirms leaving a form with unsaved changes
  static Future<bool> showUnsavedChanges(BuildContext context) async {
    final confirmed = await show(
      context: context,
      title: AppStrings.unsavedChangesDialogTitle,
      message: AppStrings.unsavedChangesDialogMessage,
      confirmText: AppStrings.unsavedChangesConfirm,
      cancelText: AppStrings.unsavedChangesCancel,
    );
    return confirmed ?? false;
  }

  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    required String cancelText,
    bool isDestructive = false,
  }) {
    return AppDialog.show<bool>(
      context: context,
      builder: (dialogContext) => Padding(
        padding: EdgeInsets.all(AppSize.p16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(
                title: title,
                onDismiss: () => dialogContext.popOnce(false),
              ),
              AppGap.h(AppSize.p16),

              // Message
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.font16W500Primary(dialogContext),
              ),
              AppGap.h(AppSize.p24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: confirmText,
                      variant: isDestructive
                          ? AppButtonVariant.destructive
                          : AppButtonVariant.primary,
                      onPressed: () => dialogContext.popOnce(true),
                    ),
                  ),
                  AppGap.w(AppSize.p12),
                  Expanded(
                    child: AppSecondaryButton(
                      label: cancelText,
                      onPressed: () => dialogContext.popOnce(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

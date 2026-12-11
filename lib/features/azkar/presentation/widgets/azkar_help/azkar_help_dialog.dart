import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_help_dialog.dart';
import 'package:sana/core/widgets/overlays/app_help_page.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_haptic_volume_illustration.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/custom_azkar_form_illustration.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/custom_azkar_open_illustration.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/custom_azkar_reorder_illustration.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/tasbeeh_counter_illustration.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/tasbeeh_create_illustration.dart';

enum AzkarHelpScope { home, tasbeeh, azkarReading, customAzkarForm }

class AzkarHelpDialog extends StatelessWidget {
  const AzkarHelpDialog({
    super.key,
    this.scope = AzkarHelpScope.home,
  });

  final AzkarHelpScope scope;

  static Future<void> show(
    BuildContext context, {
    AzkarHelpScope scope = AzkarHelpScope.home,
  }) => AppDialog.show<void>(
    context: context,
    builder: (_) => AzkarHelpDialog(scope: scope),
  );

  @override
  Widget build(BuildContext context) {
    final pages = switch (scope) {
      AzkarHelpScope.home => const [
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCreate,
          illustration: TasbeehCreateIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCounter,
          illustration: TasbeehCounterIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepHapticAndVolume,
          illustration: AzkarHapticVolumeIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepOpenCustomAzkar,
          illustration: CustomAzkarOpenIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCustomAzkarForm,
          illustration: CustomAzkarFormIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCustomAzkarReorder,
          illustration: CustomAzkarReorderIllustration(),
        ),
      ],
      AzkarHelpScope.tasbeeh => const [
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCreate,
          illustration: TasbeehCreateIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCounter,
          illustration: TasbeehCounterIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepHapticAndVolume,
          illustration: AzkarHapticVolumeIllustration(),
        ),
      ],
      AzkarHelpScope.azkarReading => const [
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCounter,
          illustration: TasbeehCounterIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepHapticAndVolume,
          illustration: AzkarHapticVolumeIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepOpenCustomAzkar,
          illustration: CustomAzkarOpenIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCustomAzkarForm,
          illustration: CustomAzkarFormIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCustomAzkarReorder,
          illustration: CustomAzkarReorderIllustration(),
        ),
      ],
      AzkarHelpScope.customAzkarForm => const [
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCustomAzkarForm,
          illustration: CustomAzkarFormIllustration(),
        ),
        AppHelpPage(
          stepText: AppStrings.azkarHelpStepCustomAzkarReorder,
          illustration: CustomAzkarReorderIllustration(),
        ),
      ],
    };

    return AppHelpDialog(
      title: AppStrings.azkarHelpTitle,
      pages: pages,
    );
  }
}

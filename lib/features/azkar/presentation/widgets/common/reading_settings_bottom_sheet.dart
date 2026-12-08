import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_options_sheet_scaffold.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_tasbeeh_settings_section.dart';
import 'package:sana/features/azkar/presentation/widgets/common/option_tile.dart';

class ReadingSettingsBottomSheet extends StatelessWidget {
  const ReadingSettingsBottomSheet({
    super.key,
    this.isNested = false,
    this.onOpenGuidance,
  });

  final bool isNested;
  final VoidCallback? onOpenGuidance;

  @override
  Widget build(BuildContext context) => AzkarOptionsSheetScaffold(
    title: AppStrings.azkarTasbeehSettingsTitle,
    isNested: isNested,
    onDismiss: () => context.popOnce(isNested ? true : null),
    children: [
      if (onOpenGuidance != null)
        OptionTile(
          icon: AppIcons.info,
          label: AppStrings.azkarHelpGuide,
          onPressed: () {
            onOpenGuidance!();
            context.popOnce();
          },
        ),
      const AzkarTasbeehSettingsSection(),
    ],
  );
}

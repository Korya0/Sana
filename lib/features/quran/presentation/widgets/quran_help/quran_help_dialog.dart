import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_help_dialog.dart';
import 'package:sana/core/widgets/overlays/app_help_page.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_auto_scroll_illustration.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_long_press_illustration.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_tasmee_illustration.dart';

class QuranHelpDialog extends StatelessWidget {
  const QuranHelpDialog({super.key});

  static Future<void> show(BuildContext context) {
    return AppDialog.show<void>(
      context: context,
      builder: (_) => const QuranHelpDialog(),
    );
  }

  @override
  Widget build(BuildContext context) => const AppHelpDialog(
    title: AppStrings.quranHelpTitle,
    pages: [
      AppHelpPage(
        stepText: AppStrings.quranHelpStepLongPress,
        illustration: QuranLongPressIllustration(),
      ),
      AppHelpPage(
        stepText: AppStrings.quranHelpStepTasmee,
        illustration: QuranTasmeeIllustration(),
      ),
      AppHelpPage(
        stepText: AppStrings.quranHelpStepAutoScroll,
        illustration: QuranAutoScrollIllustration(),
      ),
    ],
  );
}

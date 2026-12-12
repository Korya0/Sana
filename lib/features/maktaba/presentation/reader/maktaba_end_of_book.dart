import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_ornament_divider.dart';

/// The end of the text: it says the book is finished and offers the way back
/// to the shelf instead of leaving the reader on a blank page.
class MaktabaEndOfBook extends StatelessWidget {
  const MaktabaEndOfBook({
    required this.palette,
    required this.onBackToBooks,
    super.key,
  });

  final MaktabaReaderColors palette;
  final VoidCallback onBackToBooks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p16,
      vertical: AppSize.p32,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.checkCircle, size: AppSize.icon32, color: palette.accent),
        AppGap.h(AppSize.p12),
        Text(
          AppStrings.maktabaEndOfBook,
          textAlign: TextAlign.center,
          style: AppTextStyles.withOverrides(
            AppTextStyles.font16W700Primary(context),
            color: palette.accent,
          ),
        ),
        AppGap.h(AppSize.p12),
        MaktabaOrnamentDivider(palette: palette),
        AppGap.h(AppSize.p16),
        AppButton(
          label: AppStrings.maktabaBackToBooks,
          onPressed: onBackToBooks,
          isExpanded: true,
        ),
      ],
    ),
  );
}

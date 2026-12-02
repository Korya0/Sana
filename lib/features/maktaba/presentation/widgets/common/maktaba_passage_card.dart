import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

class MaktabaPassageCard extends StatelessWidget {
  const MaktabaPassageCard({
    required this.passage,
    super.key,
    this.isHadith = false,
    this.showSection = true,
    this.fontSize,
  });

  final PassageEntity passage;
  final bool isHadith;

  /// Reader font size from the library settings; null keeps the default.
  final double? fontSize;

  /// OpenITI pages repeat their chapter; the reader may show it once instead.
  final bool showSection;

  @override
  Widget build(BuildContext context) {
    final header = isHadith
        ? AppStrings.maktabaHadithNumber(passage.reference)
        : [
            if (showSection && passage.section.isNotEmpty) passage.section,
            passage.reference,
          ].where((part) => part.isNotEmpty).join(' · ');

    return AppSectionCard(
      padding: EdgeInsets.all(AppSize.p12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header.isNotEmpty) ...[
            Text(
              header,
              maxLines: AppConstants.maxOneLine,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W700Brand(context),
            ),
            AppGap.h(AppSize.p8),
          ],

          // Book text
          SelectableText(
            passage.text,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.font16W500Primary(context).copyWith(
              height: AppConstants.lineHeightZikr,
              fontSize: fontSize,
            ),
          ),

          // Source note, such as a hadith grade
          if (passage.note != null && passage.note!.isNotEmpty) ...[
            AppGap.h(AppSize.p8),
            Text(
              passage.note!,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ],
        ],
      ),
    );
  }
}

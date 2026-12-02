import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';

class MaktabaBookTile extends StatelessWidget {
  const MaktabaBookTile({
    required this.book,
    required this.onPressed,
    super.key,
    this.includeCategory = false,
  });

  final BookEntity book;
  final VoidCallback onPressed;
  final bool includeCategory;

  @override
  Widget build(BuildContext context) {
    final subtitle = maktabaBookSubtitle(
      book,
      includeCategory: includeCategory,
    );
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: subtitle.isEmpty ? book.title : '${book.title}، $subtitle',
      excludeChildSemantics: true,
      child: AppSectionCard(
        padding: EdgeInsets.all(AppSize.p12),
        child: Row(
          children: [
            // Kind icon
            Container(
              width: AppSize.w40,
              height: AppSize.w40,
              decoration: BoxDecoration(
                color: context.color.surfaceBrand,
                borderRadius: BorderRadius.circular(AppSize.r12),
              ),
              child: Icon(
                _icon(book),
                size: AppSize.icon20,
                color: context.color.iconBrand,
              ),
            ),
            AppGap.w(AppSize.p12),

            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: AppConstants.maxTwoLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    AppGap.h(AppSize.p4),
                    Text(
                      subtitle,
                      maxLines: AppConstants.maxOneLine,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                  ],
                ],
              ),
            ),
            AppGap.w(AppSize.p8),

            // Open indicator
            Icon(
              AppIcons.arrowForward,
              size: AppSize.icon20,
              color: context.color.iconSecondary,
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(BookEntity book) => switch (book.kind) {
    BookKind.hadith => AppIcons.maktabaHadith,
    BookKind.tafsir => AppIcons.maktabaTafsir,
    BookKind.openiti => maktabaCategoryIcon(book.categoryKey),
  };
}

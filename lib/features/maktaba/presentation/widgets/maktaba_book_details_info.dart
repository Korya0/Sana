import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_book_details_info_row.dart';

class MaktabaBookDetailsInfo extends StatelessWidget {
  const MaktabaBookDetailsInfo({required this.book, super.key});

  final BookEntity book;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p16,
    ),
    sliver: SliverToBoxAdapter(
      child: AppSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (book.authorDeathYear > 0)
              MaktabaBookDetailsInfoRow(
                text: AppStrings.maktabaInfoDeath(book.authorDeathYear),
              ),
            if (book.sizeKb > 0)
              MaktabaBookDetailsInfoRow(
                text: AppStrings.maktabaInfoSize(
                  maktabaSizeLabel(book.sizeKb),
                ),
              ),
            MaktabaBookDetailsInfoRow(
              text: AppStrings.maktabaInfoCategory(
                maktabaCategoryTitle(book.categoryKey),
              ),
            ),
            if (book.source.isNotEmpty)
              MaktabaBookDetailsInfoRow(
                text: AppStrings.maktabaInfoSource(book.source),
              ),
            if (book.license.isNotEmpty)
              MaktabaBookDetailsInfoRow(
                text: AppStrings.maktabaInfoLicense(book.license),
              ),
          ],
        ),
      ),
    ),
  );
}

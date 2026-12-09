import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

class MaktabaBookDetailsTitle extends StatelessWidget {
  const MaktabaBookDetailsTitle({required this.book, super.key});

  final BookEntity book;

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
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.font16W700Primary(context),
          ),
          if (book.author.isNotEmpty) ...[
            AppGap.h(AppSize.p4),
            Text(
              book.author,
              textAlign: TextAlign.center,
              style: AppTextStyles.font14W500Secondary(context),
            ),
          ],
        ],
      ),
    ),
  );
}

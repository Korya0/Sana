import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_scaffold.dart';

class MaktabaBookInfoSheet extends StatelessWidget {
  const MaktabaBookInfoSheet({required this.book, super.key});

  final BookEntity book;

  @override
  Widget build(BuildContext context) => MaktabaSheetScaffold(
    title: AppStrings.maktabaInfo,
    onDismiss: () => context.pop(),
    children: [
      if (book.author.isNotEmpty)
        Text(
          AppStrings.maktabaInfoAuthor(book.author),
          style: AppTextStyles.font14W500Primary(context),
        ),
      Text(
        AppStrings.maktabaInfoSource(book.source),
        style: AppTextStyles.font14W500Primary(context),
      ),
      Text(
        AppStrings.maktabaInfoLicense(book.license),
        style: AppTextStyles.font14W500Primary(context),
      ),
      Text(
        AppStrings.maktabaBookTextNote,
        style: AppTextStyles.font12W500Secondary(context),
      ),
    ],
  );
}

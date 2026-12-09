import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_recent_row.dart';

// Recently opened books — hidden while empty.
class MaktabaHomeRecentSection extends StatelessWidget {
  const MaktabaHomeRecentSection({required this.books, super.key});

  final List<BookEntity> books;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p16,
        ),
        sliver: const SliverToBoxAdapter(
          child: AppSectionHeader(title: AppStrings.maktabaContinueReading),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: SliverToBoxAdapter(child: MaktabaRecentRow(books: books)),
      ),
    ],
  );
}

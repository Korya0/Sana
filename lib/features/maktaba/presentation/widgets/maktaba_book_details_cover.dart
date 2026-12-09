import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

class MaktabaBookDetailsCover extends StatelessWidget {
  const MaktabaBookDetailsCover({
    required this.book,
    required this.onPressed,
    super.key,
  });

  final BookEntity book;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p8,
    ),
    sliver: SliverToBoxAdapter(
      child: Center(
        child: SizedBox(
          width: AppSize.w140,
          child: AspectRatio(
            aspectRatio: AppConstants.maktabaCoverAspectRatio,
            child: MaktabaCoverCard(book: book, onPressed: onPressed),
          ),
        ),
      ),
    ),
  );
}

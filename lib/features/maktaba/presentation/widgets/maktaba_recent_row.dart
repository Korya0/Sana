import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_navigation.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

// Horizontal row of the most recent covers. It scrolls horizontally so the
// home can show more titles without turning the section into a grid.
class MaktabaRecentRow extends StatelessWidget {
  const MaktabaRecentRow({required this.books, super.key});

  final List<BookEntity> books;

  @override
  Widget build(BuildContext context) {
    final visible = books.take(AppConstants.maktabaRecentBooksLimit).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var index = 0; index < visible.length; index++) ...[
            if (index > 0) AppGap.w(AppSize.p8),
            SizedBox(
              width: AppSize.w88,
              child: AspectRatio(
                aspectRatio: AppConstants.maktabaCoverAspectRatio,
                child: MaktabaCoverCard(
                  book: visible[index],
                  onPressed: () => unawaited(
                    MaktabaNavigation.openBook(context, visible[index]),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

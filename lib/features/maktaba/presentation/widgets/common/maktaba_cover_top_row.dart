import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_chip.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_icon_badge.dart';

// Category chip and icon, one at each end.
class MaktabaCoverTopRow extends StatelessWidget {
  const MaktabaCoverTopRow({
    required this.categoryTitle,
    required this.categoryKey,
    required this.chipSize,
    required this.badgeSide,
    required this.contentWidth,
    super.key,
  });

  final String categoryTitle;
  final String categoryKey;
  final double chipSize;
  final double badgeSide;
  final double contentWidth;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: MaktabaCoverChip(
            title: categoryTitle,
            fontSize: chipSize,
            width: contentWidth,
          ),
        ),
      ),
      MaktabaCoverIconBadge(categoryKey: categoryKey, side: badgeSide),
    ],
  );
}

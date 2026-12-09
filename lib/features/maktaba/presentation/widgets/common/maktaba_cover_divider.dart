import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';

// Thin gold hairline centred under the title
class MaktabaCoverDivider extends StatelessWidget {
  const MaktabaCoverDivider({
    required this.width,
    required this.fontSize,
    super.key,
  });

  final double width;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: fontSize * 0.7),
    child: SizedBox(
      width: width * 0.5,
      child: Divider(
        height: AppSize.borderWidth,
        thickness: AppSize.borderWidth,
        color: maktabaCoverGold.withValues(alpha: 0.75),
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// A paper-shaped loading skeleton: it keeps the sheet geometry of the real
/// page so the reader does not jump when the text arrives.
class MaktabaReaderSkeleton extends StatelessWidget {
  const MaktabaReaderSkeleton({required this.palette, super.key});

  final MaktabaReaderColors palette;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Skeletonizer(
      effect: context.shouldReduceMotion
          ? SolidColorEffect(color: palette.hairline)
          : null,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MaktabaPaperMetrics.sideInset,
          vertical: AppSize.p8,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.paper,
            borderRadius: BorderRadius.circular(AppSize.r12),
            border: Border.all(color: palette.paperEdge),
          ),
          child: Padding(
            padding: MaktabaPaperMetrics.padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var line = 0; line < 12; line++) ...[
                  Text(
                    'م' * (line.isEven ? 34 : 28),
                    style: TextStyle(fontSize: AppSize.f16, color: palette.ink),
                  ),
                  SizedBox(height: AppSize.p12),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

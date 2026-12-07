import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// Minimal placeholder for the Quran reader while it initializes.
class QuranLoadingSkeleton extends StatelessWidget {
  const QuranLoadingSkeleton({super.key});

  static const List<double> _lineWidths = [0.92, 1, 0.78, 0.96, 0.64];

  @override
  Widget build(BuildContext context) {
    final base = context.color.dividerColor;

    return Padding(
      padding: AppSize.shp.copyWith(top: AppSize.stp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Reader top bar actions
          Row(
            children: [
              _SkeletonBlock(
                width: AppSize.w48,
                height: AppSize.h18,
                color: base,
              ),
              const Spacer(),
              _SkeletonBlock(
                width: AppSize.w52,
                height: AppSize.h18,
                color: base,
              ),
              AppGap.w(AppSize.p16),
              _SkeletonBlock(
                width: AppSize.w52,
                height: AppSize.h18,
                color: base,
              ),
              AppGap.w(AppSize.p16),
              _SkeletonBlock(
                width: AppSize.w52,
                height: AppSize.h18,
                color: base,
              ),
            ],
          ),
          AppGap.h(AppSize.p24),

          // Reader page lines
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSize.contentMaxWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final widthFactor in _lineWidths) ...[
                    _SkeletonLine(widthFactor: widthFactor, color: base),
                    AppGap.h(AppSize.p16),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.widthFactor, required this.color});

  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: widthFactor,
    alignment: AlignmentDirectional.centerStart,
    child: _SkeletonBlock(height: AppSize.h12, color: color),
  );
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    required this.color,
    this.width,
  });

  final double height;
  final double? width;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppSize.r8),
    ),
  );
}

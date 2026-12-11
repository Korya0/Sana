import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_preview_widgets.dart';

/// Page showing long-press drag-to-reorder on zikr cards inside CustomAzkarFormView.
class CustomAzkarReorderIllustration extends StatefulWidget {
  const CustomAzkarReorderIllustration({super.key});

  @override
  State<CustomAzkarReorderIllustration> createState() =>
      _CustomAzkarReorderIllustrationState();
}

class _CustomAzkarReorderIllustrationState
    extends State<CustomAzkarReorderIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ms1600 * 2,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion) {
      _controller.value = 0.85;
    } else {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    final rowHeight = AppSize.h48 + AppSize.p8;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: AppSize.w260 + AppSize.w24,
          height: rowHeight * 2,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = reduceMotion ? 0.85 : _controller.value;

              // 0.00..0.22: initial order (One on top, Two below).
              // 0.22..0.38: long-press on card Two.
              // 0.38..0.72: card Two drags up while card One slides down.
              // 0.72..1.00: settled swapped order.
              final dragProgress = reduceMotion
                  ? 1.0
                  : t < 0.38
                  ? 0.0
                  : t < 0.72
                  ? AppCurves.easeInOutCubic.transform((t - 0.38) / 0.34)
                  : 1.0;

              final isHolding = !reduceMotion && t >= 0.20 && t < 0.76;
              final holdPress = !isHolding
                  ? 0.0
                  : t < 0.30
                  ? (t - 0.20) / 0.10
                  : t > 0.68
                  ? (0.76 - t) / 0.08
                  : 1.0;

              final topOffset = dragProgress * rowHeight;
              final bottomOffset = (1 - dragProgress) * rowHeight;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: topOffset,
                    left: 0,
                    right: 0,
                    child: const _ReorderTilePreview(
                      text: AppStrings.azkarHelpSampleZikrOne,
                      isActive: false,
                    ),
                  ),
                  Positioned(
                    top: bottomOffset,
                    left: 0,
                    right: 0,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: AlignmentDirectional.centerEnd,
                      children: [
                        _ReorderTilePreview(
                          text: AppStrings.azkarHelpSampleZikrTwo,
                          isActive: isHolding,
                        ),
                        if (isHolding)
                          PositionedDirectional(
                            end: AppSize.p12,
                            child: AzkarHelpTouchIndicator(
                              pressProgress: holdPress.clamp(0.0, 1.0),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReorderTilePreview extends StatelessWidget {
  const _ReorderTilePreview({
    required this.text,
    required this.isActive,
  });

  final String text;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return Transform.scale(
      scale: isActive ? 1.03 : 1.0,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSize.p16,
          vertical: AppSize.p12,
        ),
        decoration: BoxDecoration(
          color: color.secondaryScaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppSize.r16),
          border: Border.all(
            color: isActive ? color.primary : color.dividerColor,
            width: AppSize.borderWidth,
          ),
        ),
        child: Text(
          text,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
    );
  }
}

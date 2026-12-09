import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/app_selection_mark.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';

/// One sound: the row that selects it and the button that plays it.
class DhikrRepeatSoundRow extends StatefulWidget {
  const DhikrRepeatSoundRow({
    required this.sound,
    required this.isSelected,
    required this.isPlaying,
    required this.onSelected,
    required this.onPreviewToggle,
    required this.onPreviewEnded,
    super.key,
  });

  final DhikrRepeatSound sound;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback onSelected;
  final VoidCallback onPreviewToggle;
  final VoidCallback onPreviewEnded;

  @override
  State<DhikrRepeatSoundRow> createState() => _DhikrRepeatSoundRowState();
}

class _DhikrRepeatSoundRowState extends State<DhikrRepeatSoundRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: (widget.sound.durationSeconds * 1000).round(),
      ),
    );
    if (widget.isPlaying) unawaited(_play());
  }

  @override
  void didUpdateWidget(DhikrRepeatSoundRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying == oldWidget.isPlaying) return;
    if (widget.isPlaying) {
      unawaited(_play());
      return;
    }
    _progress
      ..stop()
      ..value = 0;
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  // Runs the thin line for as long as the sound plays
  Future<void> _play() async {
    try {
      await _progress.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    widget.onPreviewEnded();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    selected: widget.isSelected,
    inMutuallyExclusiveGroup: true,
    child: AppPressable(
      onPressed: widget.onSelected,
      semanticLabel: AppStrings.dhikrRepeatSoundLabel(widget.sound.number),
      semanticValue: AppStrings.dhikrRepeatSoundDuration(
        widget.sound.durationSeconds,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSize.r16),
        child: Stack(
          children: [
            _SoundRowBody(
              sound: widget.sound,
              isSelected: widget.isSelected,
              isPlaying: widget.isPlaying,
              onPreviewToggle: widget.onPreviewToggle,
            ),

            // Thin progress line under the row, no extra row
            if (widget.isPlaying) _SoundRowProgress(progress: _progress),
          ],
        ),
      ),
    ),
  );
}

// The row itself: mark, name, length and the preview action
class _SoundRowBody extends StatelessWidget {
  const _SoundRowBody({
    required this.sound,
    required this.isSelected,
    required this.isPlaying,
    required this.onPreviewToggle,
  });

  final DhikrRepeatSound sound;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback onPreviewToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return Container(
      height: AppSize.h48,
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      decoration: BoxDecoration(
        color: isSelected
            ? colors.surfaceBrand
            : colors.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r16),
        border: Border.all(
          width: AppSize.borderWidth,
          color: isSelected ? colors.borderBrand : colors.dividerColor,
        ),
      ),
      child: Row(
        children: [
          AppSelectionMark(
            isSelected: isSelected,
            style: AppSelectionMarkStyle.disc,
          ),
          AppGap.w(AppSize.p8),

          // Label and length sit together at the row's start, the way the
          // board draws them; the slack between them and the play disc is
          // what holds the disc on the row's outer edge.
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Label, spoken by the row itself
                  Flexible(
                    child: ExcludeSemantics(
                      child: Text(
                        AppStrings.dhikrRepeatSoundLabel(sound.number),
                        maxLines: AppConstants.maxOneLine,
                        overflow: TextOverflow.ellipsis,
                        style: isSelected
                            ? AppTextStyles.font12W700OnPrimary(context)
                            : AppTextStyles.font13W700Primary(context),
                      ),
                    ),
                  ),
                  AppGap.w(AppSize.p8),

                  // Length, part of the row's spoken value
                  ExcludeSemantics(
                    child: Text(
                      AppStrings.dhikrRepeatSoundDuration(
                        sound.durationSeconds,
                      ),
                      maxLines: AppConstants.maxOneLine,
                      overflow: TextOverflow.ellipsis,
                      style: isSelected
                          ? AppTextStyles.font11W700OnPrimary(context)
                          : AppTextStyles.font12W500Secondary(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _PreviewButton(
            isPlaying: isPlaying,
            isOnBrand: isSelected,
            onPressed: onPreviewToggle,
          ),
        ],
      ),
    );
  }
}

// Play or stop inside the row: an outlined circle on a plain row, a white
// disc on the selected one so it stays readable on the brand fill.
class _PreviewButton extends StatelessWidget {
  const _PreviewButton({
    required this.isPlaying,
    required this.isOnBrand,
    required this.onPressed,
  });

  final bool isPlaying;
  final bool isOnBrand;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    // On the selected row the disc is white, so the glyph is the fixed ink
    // colour: it keeps 21:1 on the disc in both themes
    final foreground = isOnBrand ? AppColorsCommon.black : colors.iconBrand;

    return AppPressable(
      onPressed: onPressed,
      semanticLabel: isPlaying
          ? AppStrings.dhikrRepeatPreviewStop
          : AppStrings.dhikrRepeatPreview,
      // The tap box keeps the 48 floor while the ring it draws stays small
      // and hugs the row's outer edge, as the board shows it.
      child: SizedBox(
        width: AppSize.p48,
        height: AppSize.p48,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            width: AppSize.w24,
            height: AppSize.w24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOnBrand ? AppColorsCommon.white : null,
              border: Border.all(
                width: AppSize.borderWidth,
                color: isOnBrand ? AppColorsCommon.white : foreground,
              ),
            ),
            child: Icon(
              isPlaying ? AppIcons.stop : AppIcons.play,
              size: AppSize.icon10,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

// Progress line across the bottom of a playing row
class _SoundRowProgress extends StatelessWidget {
  const _SoundRowProgress({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    start: 0,
    end: 0,
    bottom: 0,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) => FractionallySizedBox(
          widthFactor: progress.value,
          child: Container(height: AppSize.p2, color: context.color.primary),
        ),
      ),
    ),
  );
}

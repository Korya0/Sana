import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';

/// One sound as a tile: a disc, the sound's name, and nothing else.
///
/// One tap picks the sound and plays it; a second tap on the tile that is
/// playing stops it. While it plays the disc fills and a ring around it shows
/// how much of the sound is left.
class DhikrRepeatSoundTile extends StatefulWidget {
  const DhikrRepeatSoundTile({
    required this.sound,
    required this.isSelected,
    required this.isPlaying,
    required this.onPressed,
    required this.onPreviewEnded,
    super.key,
  });

  final DhikrRepeatSound sound;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback onPressed;
  final VoidCallback onPreviewEnded;

  @override
  State<DhikrRepeatSoundTile> createState() => _DhikrRepeatSoundTileState();
}

class _DhikrRepeatSoundTileState extends State<DhikrRepeatSoundTile>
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
  void didUpdateWidget(DhikrRepeatSoundTile oldWidget) {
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

  // Runs the ring for as long as the sound plays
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
      onPressed: widget.onPressed,
      semanticLabel: AppStrings.dhikrRepeatSoundLabel(widget.sound.number),
      semanticValue: widget.isPlaying
          ? AppStrings.dhikrRepeatPreviewStop
          : AppStrings.dhikrRepeatPreview,
      child: Container(
        constraints: BoxConstraints(minHeight: AppSize.h64),
        padding: EdgeInsets.symmetric(
          horizontal: AppSize.p4,
          vertical: AppSize.p8,
        ),
        decoration: BoxDecoration(
          // A tint light enough to keep the brand label readable on it
          // at 4.5:1 in the light theme
          color: widget.isSelected
              ? context.color.primary.withValues(
                  alpha: AppConstants.opacityGhost / 3,
                )
              : context.color.secondaryScaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppSize.r12),
          border: Border.all(
            width: widget.isSelected
                ? AppSize.borderWidth * 2
                : AppSize.borderWidth,
            color: widget.isSelected
                ? context.color.borderBrand
                : context.color.dividerColor,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SoundDisc(
              isSelected: widget.isSelected,
              isPlaying: widget.isPlaying,
              progress: _progress,
            ),
            AppGap.h(AppSize.p6),
            // Spoken by the tile itself, so the name is not read twice
            ExcludeSemantics(
              child: Text(
                AppStrings.dhikrRepeatSoundLabel(widget.sound.number),
                maxLines: AppConstants.maxTwoLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: widget.isSelected
                    ? AppTextStyles.font12W700Brand(context)
                    : AppTextStyles.font12W700Primary(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The disc: outlined while the sound rests, filled and ringed while it plays
class _SoundDisc extends StatelessWidget {
  const _SoundDisc({
    required this.isSelected,
    required this.isPlaying,
    required this.progress,
  });

  final bool isSelected;
  final bool isPlaying;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return SizedBox(
      width: AppSize.h30,
      height: AppSize.h30,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // How much of the sound is left, drawn around the disc
          if (isPlaying)
            Positioned.fill(
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: progress,
                  builder: (context, _) => CircularProgressIndicator(
                    value: progress.value,
                    strokeWidth: AppSize.borderWidth * 2,
                    backgroundColor: colors.primary.withValues(
                      alpha: AppConstants.opacityFaint,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  ),
                ),
              ),
            ),
          Container(
            width: AppSize.w24,
            height: AppSize.w24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPlaying ? colors.primary : null,
              border: Border.all(
                width: AppSize.borderWidth,
                color: isPlaying
                    ? colors.primary
                    : isSelected
                    ? colors.borderBrand
                    : colors.dividerColor,
              ),
            ),
            child: Center(
              child: isPlaying
                  ? _EqualizerBars(color: colors.iconOnPrimary)
                  : Icon(
                      AppIcons.volume,
                      size: AppSize.icon16,
                      color: isSelected
                          ? colors.iconBrand
                          : colors.iconSecondary,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// Three bars of a running equalizer, sized off the disc they sit in
class _EqualizerBars extends StatelessWidget {
  const _EqualizerBars({required this.color});

  final Color color;

  // Bar heights as a share of the disc, the middle one the tallest
  static const double _shortBar = 0.34;
  static const double _tallBar = 0.62;
  static const double _middleBar = 0.46;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      _bar(_shortBar),
      AppGap.w(AppSize.p2),
      _bar(_tallBar),
      AppGap.w(AppSize.p2),
      _bar(_middleBar),
    ],
  );

  Widget _bar(double share) => Container(
    width: AppSize.p2,
    height: AppSize.w24 * share,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppSize.circularRadius),
    ),
  );
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';

class SalawatRepeatSoundTile extends StatefulWidget {
  const SalawatRepeatSoundTile({
    required this.sound,
    required this.isSelected,
    required this.isPlaying,
    required this.onPressed,
    required this.onPreviewEnded,
    super.key,
  });

  final SalawatRepeatSound sound;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback onPressed;
  final VoidCallback onPreviewEnded;

  @override
  State<SalawatRepeatSoundTile> createState() => _SalawatRepeatSoundTileState();
}

class _SalawatRepeatSoundTileState extends State<SalawatRepeatSoundTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  Timer? _timer;
  bool _reduceMotion = false;
  bool _initialPlayHandled = false;

  Duration get _soundDuration => Duration(
    milliseconds:
        (widget.sound.durationSeconds * Duration.millisecondsPerSecond).round(),
  );

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _soundDuration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = context.shouldReduceMotion;
    if (widget.isPlaying && !_initialPlayHandled) {
      _initialPlayHandled = true;
      unawaited(_play());
    }
  }

  @override
  void didUpdateWidget(SalawatRepeatSoundTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sound != oldWidget.sound) {
      _progress.duration = _soundDuration;
    }
    if (widget.isPlaying == oldWidget.isPlaying) return;
    if (widget.isPlaying) {
      _initialPlayHandled = true;
      unawaited(_play());
      return;
    }
    _initialPlayHandled = false;
    _timer?.cancel();
    _progress
      ..stop()
      ..value = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  // Ring progress
  Future<void> _play() async {
    if (_reduceMotion) {
      _timer?.cancel();
      _timer = Timer(_soundDuration, () {
        if (mounted) widget.onPreviewEnded();
      });
      return;
    }
    try {
      await _progress.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    widget.onPreviewEnded();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = math.max(
      AppSize.w52,
      math.max(AppSize.h48, AppConstants.minTapTarget),
    );

    return Semantics(
      selected: widget.isSelected,
      inMutuallyExclusiveGroup: true,
      child: ConstrainedBox(
        constraints: BoxConstraints.tightFor(width: resolvedWidth),
        child: AppPressable(
          onPressed: widget.onPressed,
          semanticLabel: AppStrings.salawatRepeatSoundLabel(
            widget.sound.number,
          ),
          semanticValue: widget.isPlaying
              ? AppStrings.salawatRepeatPreviewStop
              : AppStrings.salawatRepeatPreview,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSize.p4,
              vertical: AppSize.p8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SoundDisc(
                  isSelected: widget.isSelected,
                  isPlaying: widget.isPlaying,
                  progress: _progress,
                ),
                AppGap.h(AppSize.p4),
                // Name text
                ExcludeSemantics(
                  child: Text(
                    AppStrings.salawatRepeatSoundLabel(widget.sound.number),
                    maxLines: AppConstants.maxTwoLines,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: widget.isSelected
                        ? AppTextStyles.withOverrides(
                            AppTextStyles.font11W700Primary(context),
                            color: context.color.textBrand,
                          )
                        : AppTextStyles.font11W700Primary(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Sound disc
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
          // Progress ring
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

// Equalizer bars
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
      _EqualizerBar(share: _shortBar, color: color),
      AppGap.w(AppSize.p2),
      _EqualizerBar(share: _tallBar, color: color),
      AppGap.w(AppSize.p2),
      _EqualizerBar(share: _middleBar, color: color),
    ],
  );
}

class _EqualizerBar extends StatelessWidget {
  const _EqualizerBar({required this.share, required this.color});

  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.p2,
    height: AppSize.w24 * share,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppSize.circularRadius),
    ),
  );
}

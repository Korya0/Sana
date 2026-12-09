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
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';

class DhikrRepeatSoundSection extends StatelessWidget {
  const DhikrRepeatSoundSection({
    required this.selected,
    required this.playing,
    required this.onSelected,
    required this.onPreviewToggle,
    required this.onPreviewEnded,
    super.key,
  });

  final DhikrRepeatSound selected;
  final DhikrRepeatSound? playing;
  final ValueChanged<DhikrRepeatSound> onSelected;
  final ValueChanged<DhikrRepeatSound> onPreviewToggle;
  final VoidCallback onPreviewEnded;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppSectionHeader(
        title: AppStrings.dhikrRepeatSoundSection,
        trailing: ExcludeSemantics(
          child: Text(
            AppStrings.dhikrRepeatSoundCount(DhikrRepeatSound.values.length),
            maxLines: AppConstants.maxOneLine,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ),
      AppGap.h(AppSize.p4),
      for (final sound in DhikrRepeatSound.values) ...[
        DhikrRepeatSoundRow(
          key: ValueKey(sound),
          sound: sound,
          isSelected: sound == selected,
          isPlaying: sound == playing,
          onSelected: () => onSelected(sound),
          onPreviewToggle: () => onPreviewToggle(sound),
          onPreviewEnded: onPreviewEnded,
        ),
        if (sound != DhikrRepeatSound.values.last) AppGap.h(AppSize.p2),
      ],
    ],
  );
}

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
  Widget build(BuildContext context) {
    final colors = context.color;
    final isSelected = widget.isSelected;
    final label = AppStrings.dhikrRepeatSoundLabel(widget.sound.number);
    final duration = AppStrings.dhikrRepeatSoundDuration(
      widget.sound.durationSeconds,
    );

    return Semantics(
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: AppPressable(
        onPressed: widget.onSelected,
        semanticLabel: label,
        semanticValue: duration,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSize.r16),
          child: Stack(
            children: [
              Container(
                height: AppSize.h48,
                padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.surfaceBrand
                      : colors.secondaryScaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(AppSize.r16),
                  border: Border.all(
                    width: AppSize.borderWidth,
                    color: isSelected
                        ? colors.borderBrand
                        : colors.dividerColor,
                  ),
                ),
                child: Row(
                  children: [
                    // Selection mark
                    if (isSelected)
                      Icon(
                        AppIcons.checkCircle,
                        size: AppSize.icon20,
                        color: colors.textOnPrimary,
                      )
                    else
                      Container(
                        width: AppSize.icon20,
                        height: AppSize.icon20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: AppSize.borderWidth,
                            color: colors.iconSecondary,
                          ),
                        ),
                      ),
                    AppGap.w(AppSize.p8),

                    // Label, spoken by the row itself
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(
                          label,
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
                    Flexible(
                      child: ExcludeSemantics(
                        child: Text(
                          duration,
                          maxLines: AppConstants.maxOneLine,
                          overflow: TextOverflow.ellipsis,
                          style: isSelected
                              ? AppTextStyles.font11W700OnPrimary(context)
                              : AppTextStyles.font12W500Secondary(context),
                        ),
                      ),
                    ),
                    AppGap.w(AppSize.p8),

                    // Preview
                    AppPressable(
                      onPressed: widget.onPreviewToggle,
                      semanticLabel: widget.isPlaying
                          ? AppStrings.dhikrRepeatPreviewStop
                          : AppStrings.dhikrRepeatPreview,
                      child: SizedBox(
                        width: AppSize.h48,
                        height: AppSize.h48,
                        child: Center(
                          child: Container(
                            width: AppSize.h40,
                            height: AppSize.h40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.isPlaying
                                  ? colors.surfaceBrand
                                  : colors.surfaceDisabled,
                              border: Border.all(
                                width: AppSize.borderWidth,
                                color: widget.isPlaying
                                    ? colors.borderBrand
                                    : colors.iconPrimary,
                              ),
                            ),
                            child: Icon(
                              widget.isPlaying ? AppIcons.pause : AppIcons.play,
                              size: AppSize.icon16,
                              color: widget.isPlaying
                                  ? colors.textOnPrimary
                                  : colors.iconPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Thin progress line under the row, no extra row
              if (widget.isPlaying)
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: 0,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) => FractionallySizedBox(
                        widthFactor: _progress.value,
                        child: Container(
                          height: AppSize.p2,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_row.dart';

/// The three bundled sounds, one row each.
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
        showAccent: false,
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

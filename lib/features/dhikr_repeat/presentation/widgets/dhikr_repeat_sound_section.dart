import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_tile.dart';

/// The three bundled sounds, side by side as tiles.
class DhikrRepeatSoundSection extends StatelessWidget {
  const DhikrRepeatSoundSection({
    required this.selected,
    required this.playing,
    required this.onSelected,
    required this.onPreviewEnded,
    super.key,
  });

  final DhikrRepeatSound selected;
  final DhikrRepeatSound? playing;
  final ValueChanged<DhikrRepeatSound> onSelected;
  final VoidCallback onPreviewEnded;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppSectionHeader(
        title: AppStrings.dhikrRepeatSoundSection,
        showAccent: false,
        titleStyle: AppTextStyles.font16W700Brand(context),
        trailing: ExcludeSemantics(
          child: Text(
            AppStrings.dhikrRepeatSoundCount(DhikrRepeatSound.values.length),
            maxLines: AppConstants.maxOneLine,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ),
      AppGap.h(AppSize.p16 + AppSize.borderWidth),

      // The three tiles share one height, whichever of them wraps its name
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final sound in DhikrRepeatSound.values) ...[
              if (sound != DhikrRepeatSound.values.first) AppGap.w(AppSize.p12),
              Expanded(
                child: DhikrRepeatSoundTile(
                  key: ValueKey(sound),
                  sound: sound,
                  isSelected: sound == selected,
                  isPlaying: sound == playing,
                  onPressed: () => onSelected(sound),
                  onPreviewEnded: onPreviewEnded,
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

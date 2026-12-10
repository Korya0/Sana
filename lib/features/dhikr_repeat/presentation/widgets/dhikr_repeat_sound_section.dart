import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_tile.dart';

/// The bundled sounds as one strip, like the Quran reading strip on Home.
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
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppSectionHeader(title: AppStrings.dhikrRepeatSoundSection),
      AppGap.h(AppSize.p8),
      AppActionToolbar(
        direction: Axis.horizontal,
        shouldSpreadHorizontally: true,
        items: [
          for (final sound in DhikrRepeatSound.values)
            DhikrRepeatSoundTile(
              key: ValueKey(sound),
              sound: sound,
              isSelected: sound == selected,
              isPlaying: sound == playing,
              onPressed: () => onSelected(sound),
              onPreviewEnded: onPreviewEnded,
            ),
        ],
      ),
    ],
  );
}

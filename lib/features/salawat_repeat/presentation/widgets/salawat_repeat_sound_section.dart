import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_sound_tile.dart';

class SalawatRepeatSoundSection extends StatelessWidget {
  const SalawatRepeatSoundSection({
    required this.selected,
    required this.playing,
    required this.onSelected,
    required this.onPreviewEnded,
    super.key,
  });

  final SalawatRepeatSound selected;
  final SalawatRepeatSound? playing;
  final ValueChanged<SalawatRepeatSound> onSelected;
  final VoidCallback onPreviewEnded;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppSectionHeader(title: AppStrings.salawatRepeatSoundSection),
      AppGap.h(AppSize.p8),
      AppActionToolbar(
        direction: Axis.horizontal,
        shouldSpreadHorizontally: true,
        items: [
          for (final sound in SalawatRepeatSound.values)
            SalawatRepeatSoundTile(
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

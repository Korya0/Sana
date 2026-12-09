import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_interval_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_section.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_window_section.dart';

/// Everything the user can change: the sound, the interval and the window.
class DhikrRepeatSettingsSection extends StatelessWidget {
  const DhikrRepeatSettingsSection({
    required this.settings,
    required this.playing,
    required this.onSoundSelected,
    required this.onPreviewToggle,
    required this.onPreviewEnded,
    required this.onIntervalChanged,
    required this.onWindowChanged,
    required this.onCustomStartChanged,
    required this.onCustomEndChanged,
    super.key,
  });

  final DhikrRepeatSettingsEntity settings;
  final DhikrRepeatSound? playing;
  final ValueChanged<DhikrRepeatSound> onSoundSelected;
  final ValueChanged<DhikrRepeatSound> onPreviewToggle;
  final VoidCallback onPreviewEnded;
  final ValueChanged<int> onIntervalChanged;
  final ValueChanged<DhikrRepeatWindow> onWindowChanged;
  final ValueChanged<int> onCustomStartChanged;
  final ValueChanged<int> onCustomEndChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      DhikrRepeatSoundSection(
        selected: settings.sound,
        playing: playing,
        onSelected: onSoundSelected,
        onPreviewToggle: onPreviewToggle,
        onPreviewEnded: onPreviewEnded,
      ),
      AppGap.h(AppSize.p6),
      const AppSectionHeader(
        title: AppStrings.dhikrRepeatIntervalSection,
        showAccent: false,
      ),
      AppGap.h(AppSize.p6),
      DhikrRepeatIntervalCard(
        minutes: settings.intervalMinutes,
        canDecrease:
            settings.intervalMinutes > DhikrRepeatConstants.intervalMinMinutes,
        canIncrease:
            settings.intervalMinutes < DhikrRepeatConstants.intervalMaxMinutes,
        onDecrease: () => onIntervalChanged(
          settings.intervalMinutes - DhikrRepeatConstants.intervalStepMinutes,
        ),
        onIncrease: () => onIntervalChanged(
          settings.intervalMinutes + DhikrRepeatConstants.intervalStepMinutes,
        ),
      ),
      AppGap.h(AppSize.p8),
      DhikrRepeatWindowSection(
        settings: settings,
        onWindowChanged: onWindowChanged,
        onCustomStartChanged: onCustomStartChanged,
        onCustomEndChanged: onCustomEndChanged,
      ),
    ],
  );
}

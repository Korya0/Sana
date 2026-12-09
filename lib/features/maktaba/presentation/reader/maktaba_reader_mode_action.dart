import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

// Toggles between paged and continuous reading.
class MaktabaReaderModeAction extends StatelessWidget {
  const MaktabaReaderModeAction({
    required this.settings,
    required this.palette,
    required this.onToggle,
    super.key,
  });

  final MaktabaSettingsEntity settings;
  final MaktabaReaderPalette palette;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final nextMode = settings.readerMode.toggled;
    return AppIconButton(
      icon: nextMode == MaktabaReaderMode.continuous
          ? AppIcons.list
          : AppIcons.maktabaTafsir,
      tooltip: nextMode == MaktabaReaderMode.continuous
          ? AppStrings.maktabaReaderModeContinuous
          : AppStrings.maktabaReaderModePaged,
      color: palette.ink,
      onPressed: onToggle,
    );
  }
}

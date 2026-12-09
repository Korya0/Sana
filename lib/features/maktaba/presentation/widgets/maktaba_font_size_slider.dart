import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';

class MaktabaFontSizeSlider extends StatelessWidget {
  const MaktabaFontSizeSlider({
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
    super.key,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) => Slider(
    value: value.clamp(
      MaktabaSettingsEntity.minReaderFontSize,
      MaktabaSettingsEntity.maxReaderFontSize,
    ),
    min: MaktabaSettingsEntity.minReaderFontSize,
    max: MaktabaSettingsEntity.maxReaderFontSize,
    divisions: AppConstants.fontSizeSliderDivisions,
    activeColor: context.color.iconNeutral,
    inactiveColor: context.color.surfaceDisabled,
    onChanged: onChanged,
    onChangeEnd: onChangeEnd,
  );
}

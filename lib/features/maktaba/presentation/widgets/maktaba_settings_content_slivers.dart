import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_settings_downloaded_section.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_settings_font_section.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_settings_sources_note.dart';

// Settings form. Shown immediately with the defaults while the stored values
// load; [enabled] turns the controls on once those values are in place.
class MaktabaSettingsContentSlivers extends StatelessWidget {
  const MaktabaSettingsContentSlivers({
    required this.settings,
    required this.cacheMegabytes,
    required this.isBusy,
    required this.enabled,
    required this.onClear,
    required this.onFontSizeChanged,
    super.key,
  });

  final MaktabaSettingsEntity settings;
  final double cacheMegabytes;
  final bool isBusy;
  final bool enabled;
  final VoidCallback? onClear;
  final ValueChanged<double> onFontSizeChanged;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      MaktabaSettingsDownloadedSection(
        cacheMegabytes: cacheMegabytes,
        isBusy: isBusy,
        onClear: onClear,
      ),
      MaktabaSettingsFontSection(
        fontSize: settings.readerFontSize,
        isEnabled: enabled && !isBusy,
        onChangeEnd: onFontSizeChanged,
      ),
      const MaktabaSettingsSourcesNote(),
      SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
    ],
  );
}

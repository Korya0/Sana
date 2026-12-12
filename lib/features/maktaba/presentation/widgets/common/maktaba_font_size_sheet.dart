import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/overlays/app_sheet_body.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_fold_button.dart';

/// Font size with a live preview: the sample text reflows as the slider moves,
/// so the size is chosen by reading it rather than by guessing a number.
class MaktabaFontSizeSheet extends StatefulWidget {
  const MaktabaFontSizeSheet({
    required this.fontSize,
    required this.onChanged,
    super.key,
  });

  final double fontSize;
  final ValueChanged<double> onChanged;

  @override
  State<MaktabaFontSizeSheet> createState() => _MaktabaFontSizeSheetState();
}

class _MaktabaFontSizeSheetState extends State<MaktabaFontSizeSheet> {
  late double _size = widget.fontSize;

  void _onChanged(double value) {
    setState(() => _size = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: AppSize.p12,
      end: AppSize.p12,
      top: AppSize.p4,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MaktabaSheetFoldButton(),
        Flexible(
          child: AppSheetBody(
            children: [
              Row(
                children: [
                  Icon(
                    AppIcons.maktabaFontSize,
                    size: AppSize.icon20,
                    color: context.color.iconBrand,
                  ),
                  AppGap.w(AppSize.p8),
                  Expanded(
                    child: Text(
                      AppStrings.fontSize,
                      textAlign: TextAlign.start,
                      style: AppTextStyles.font14W700Primary(context),
                    ),
                  ),
                  Text(
                    AppStrings.maktabaFontSizeValue(_size.round()),
                    style: AppTextStyles.font14W700Brand(context),
                  ),
                ],
              ),
              Slider(
                value: _size,
                min: MaktabaSettingsEntity.minReaderFontSize,
                max: MaktabaSettingsEntity.maxReaderFontSize,
                divisions: AppConstants.maktabaFontSizeDivisions,
                label: AppStrings.maktabaFontSizeValue(_size.round()),
                onChanged: _onChanged,
              ),
              AppGap.h(AppSize.p8),
              Text(
                AppStrings.maktabaFontPreview,
                textAlign: TextAlign.start,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.withOverrides(
                  AppTextStyles.font16W500Primary(context),
                  fontSize: _size,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

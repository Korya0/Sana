import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_font_size_section.dart';

class MaktabaSettingsFontSection extends StatelessWidget {
  const MaktabaSettingsFontSection({
    required this.fontSize,
    required this.isEnabled,
    required this.onChangeEnd,
    super.key,
  });

  final double fontSize;
  final bool isEnabled;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p24,
        ),
        sliver: const SliverToBoxAdapter(
          child: AppSectionHeader(title: AppStrings.fontSize),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.only(
          left: AppSize.p16,
          right: AppSize.p16,
          top: AppSize.p12,
        ),
        sliver: SliverToBoxAdapter(
          child: _FontCard(
            fontSize: fontSize,
            isEnabled: isEnabled,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ),
    ],
  );
}

class _FontCard extends StatelessWidget {
  const _FontCard({
    required this.fontSize,
    required this.isEnabled,
    required this.onChangeEnd,
  });

  final double fontSize;
  final bool isEnabled;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p12,
      vertical: AppSize.p8,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.maktabaFontSizeSubtitle,
          style: AppTextStyles.font12W500Secondary(context),
        ),
        MaktabaFontSizeSection(
          fontSize: fontSize,
          isEnabled: isEnabled,
          onChangeEnd: onChangeEnd,
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_segmented_control.dart';

class ZakatCalculationSettingsCard extends StatelessWidget {
  const ZakatCalculationSettingsCard({
    required this.prices,
    required this.nisabBasis,
    required this.nisabValue,
    required this.onNisabBasisChanged,
    required this.onEditPrices,
    super.key,
  });

  final MetalPricesEntity? prices;
  final NisabBasis nisabBasis;
  final double? nisabValue;
  final ValueChanged<NisabBasis> onNisabBasisChanged;
  final VoidCallback onEditPrices;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Text(
            AppStrings.zakatNisabTitle,
            style: AppTextStyles.font14W700Primary(context),
          ),
          AppGap.h(AppSize.p8),

          // Nisab
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 144,
                child: ZakatSegmentedControl<NisabBasis>(
                  compact: true,
                  selected: nisabBasis,
                  onChanged: onNisabBasisChanged,
                  options: const [
                    ZakatSegmentOption(
                      value: NisabBasis.gold,
                      label: AppStrings.zakatNisabGold,
                    ),
                    ZakatSegmentOption(
                      value: NisabBasis.silver,
                      label: AppStrings.zakatNisabSilver,
                    ),
                  ],
                ),
              ),
              AppGap.w(AppSize.p12),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppPressable(
                    onPressed: onEditPrices,
                    semanticLabel: AppStrings.zakatEditPrices,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.edit,
                          size: AppSize.icon16,
                          color: context.color.iconBrand,
                        ),
                        AppGap.h(AppSize.p4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                nisabValue == null
                                    ? AppStrings.zakatNisabMissing
                                    : ZakatNumberFormatter.amount(nisabValue!),
                                textDirection: nisabValue == null
                                    ? null
                                    : TextDirection.ltr,
                                textAlign: TextAlign.end,
                                style: nisabValue == null
                                    ? AppTextStyles.font11W500Disabled(
                                        context,
                                      ).copyWith(color: context.color.errorText)
                                    : AppTextStyles.font14W700Primary(context),
                              ),
                            ),
                            if (nisabValue != null) ...[
                              AppGap.w(AppSize.p4),
                              Text(
                                AppStrings.zakatCurrency,
                                style: AppTextStyles.font12W500Secondary(context),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
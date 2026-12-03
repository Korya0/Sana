import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_status_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_segmented_control.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_status_banner.dart';

class ZakatSummaryCard extends StatelessWidget {
  const ZakatSummaryCard({
    required this.prices,
    required this.nisabBasis,
    required this.nisabValue,
    required this.result,
    required this.status,
    required this.onEditGoldPrices,
    required this.onEditSilverPrice,
    required this.onNisabBasisChanged,
    required this.onCopy,
    required this.onBreakdown,
    super.key,
  });

  final MetalPricesEntity? prices;
  final NisabBasis nisabBasis;
  final double? nisabValue;
  final ZakatResultEntity result;
  final ZakatStatus status;
  final VoidCallback onEditGoldPrices;
  final VoidCallback onEditSilverPrice;
  final ValueChanged<NisabBasis> onNisabBasisChanged;
  final VoidCallback onCopy;
  final VoidCallback onBreakdown;

  @override
  Widget build(BuildContext context) {
    final canCopy = result.total > 0;
    final canShowBreakdown = result.canShowBreakdown;

    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Prices header
          Text(
            AppStrings.zakatPricesTitle,
            style: AppTextStyles.font16W700Primary(context),
          ),
          AppGap.h(AppSize.p12),
          Row(
            children: [
              Expanded(
                child: _PriceColumn(
                  label: AppStrings.zakatGold,
                  subtitle: 'عيار 21',
                  value: prices?.gold21PerGram,
                  onEdit: onEditGoldPrices,
                  editTooltip: AppStrings.zakatEdit,
                ),
              ),
              AppGap.w(AppSize.p12),
              Expanded(
                child: _PriceColumn(
                  label: AppStrings.zakatSilver,
                  value: prices?.silverPerGram,
                  onEdit: onEditSilverPrice,
                  editTooltip: AppStrings.zakatEdit,
                ),
              ),
            ],
          ),
          if (prices == null)
            Padding(
              padding: EdgeInsets.only(top: AppSize.p8),
              child: Text(
                AppStrings.zakatPricesMissing,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
          AppGap.h(AppSize.p16),
          // Nisab section
          Text(
            AppStrings.zakatNisabTitle,
            style: AppTextStyles.font14W700Primary(context),
          ),
          AppGap.h(AppSize.p8),
          ZakatSegmentedControl<NisabBasis>(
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
          AppGap.h(AppSize.p12),
          Text(
            nisabValue == null
                ? '—'
                : ZakatNumberFormatter.withCurrency(nisabValue!),
            textDirection: nisabValue == null ? null : TextDirection.ltr,
            style: AppTextStyles.font20W700Primary(context),
          ),
          if (nisabValue == null) ...[
            AppGap.h(AppSize.p4),
            Text(
              AppStrings.zakatNisabMissing,
              style: AppTextStyles.font12W500Secondary(
                context,
              ).copyWith(color: context.color.errorText),
            ),
          ],
          AppGap.h(AppSize.p20),
          // Zakat due
          Text(
            AppStrings.zakatTotalLabel,
            style: AppTextStyles.font14W500Secondary(context),
          ),
          AppGap.h(AppSize.p8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppPressable(
                  onPressed: canShowBreakdown ? onBreakdown : null,
                  semanticLabel: AppStrings.zakatTotalLabel,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: ZakatNumberFormatter.amount(result.total),
                            style: AppTextStyles.font48W700Brand(context),
                          ),
                          TextSpan(
                            text: ' ${AppStrings.zakatCurrency}',
                            style: AppTextStyles.font16W700Primary(
                              context,
                            ).copyWith(color: context.color.textSecondary),
                          ),
                        ],
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
              ),
              if (canCopy)
                AppIconButton(
                  icon: AppIcons.copy,
                  tooltip: AppStrings.zakatCopyTotal,
                  onPressed: onCopy,
                ),
            ],
          ),
          if (canShowBreakdown) ...[
            AppGap.h(AppSize.p8),
            Text(
              AppStrings.zakatTotalTapHint,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W500Secondary(context),
            ),
          ],
          AppGap.h(AppSize.p16),
          ZakatStatusBanner(status: status),
        ],
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({
    required this.label,
    required this.value,
    required this.onEdit,
    required this.editTooltip,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final double? value;
  final VoidCallback onEdit;
  final String editTooltip;

  @override
  Widget build(BuildContext context) {
    final valueText = value == null || value == 0
        ? '—'
        : '${ZakatNumberFormatter.price(value!)} ${AppStrings.zakatCurrency}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSize.p4,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                ],
              ),
            ),
            AppIconButton(
              icon: AppIcons.edit,
              tooltip: editTooltip,
              onPressed: onEdit,
            ),
          ],
        ),
        Text(
          valueText,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.font14W500Secondary(context),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_status_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_status_banner.dart';

class ZakatResultCard extends StatelessWidget {
  const ZakatResultCard({
    required this.result,
    required this.status,
    required this.onCopy,
    required this.onBreakdown,
    super.key,
  });

  final ZakatResultEntity result;
  final ZakatStatus status;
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
          // Label
          Text(
            AppStrings.zakatTotalLabel,
            style: AppTextStyles.font14W500Secondary(context),
          ),
          AppGap.h(AppSize.p8),

          // Amount
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppPressable(
                  onPressed: canShowBreakdown ? onBreakdown : null,
                  semanticLabel: AppStrings.zakatTotalLabel,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            ZakatNumberFormatter.amount(result.total),
                            textDirection: TextDirection.ltr,
                            style: AppTextStyles.font24W700Brand(context),
                          ),
                        ),
                      ),
                      AppGap.w(AppSize.p8),
                      Padding(
                        padding: EdgeInsets.only(bottom: AppSize.p4),
                        child: Text(
                          AppStrings.zakatCurrency,
                          style: AppTextStyles.font14W500Secondary(context),
                        ),
                      ),
                    ],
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
          AppGap.h(AppSize.p12),

          // Status
          ZakatStatusBanner(status: status),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_info_content_builder.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatNisabSheet extends StatelessWidget {
  const ZakatNisabSheet({required this.prices, super.key});

  final MetalPricesEntity? prices;

  @override
  Widget build(BuildContext context) {
    final content = ZakatInfoContentBuilder.forTopic(ZakatInfoTopic.nisab);
    final goldNisab = _goldNisab();
    final silverNisab = _silverNisab();

    return ZakatSheetScaffold(
      title: content.title,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (content.intro != null) ...[
              Text(
                content.intro!,
                style: AppTextStyles.font14W500Secondary(context),
              ),
              AppGap.h(AppSize.p16),
            ],
            _NisabValueRow(
              label: AppStrings.zakatNisabGoldBasis,
              value: goldNisab,
            ),
            AppGap.h(AppSize.p8),
            _NisabValueRow(
              label: AppStrings.zakatNisabSilverBasis,
              value: silverNisab,
            ),
            AppGap.h(AppSize.p16),
            for (var i = 0; i < content.sections.length; i++) ...[
              if (content.sections[i].title != null) ...[
                Text(
                  content.sections[i].title!,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                AppGap.h(AppSize.p8),
              ],
              Text(
                content.sections[i].body,
                style: AppTextStyles.font14W500Secondary(context),
              ),
              if (i < content.sections.length - 1) AppGap.h(AppSize.p16),
            ],
          ],
        ),
      ],
    );
  }

  String _goldNisab() {
    final p = prices;
    if (p == null || p.gold21PerGram <= 0) return '—';
    final value = AppConstants.zakatGoldNisabGrams * p.gold21PerGram;
    return ZakatNumberFormatter.withCurrency(value);
  }

  String _silverNisab() {
    final p = prices;
    if (p == null || p.silverPerGram <= 0) return '—';
    final value = AppConstants.zakatSilverNisabGrams * p.silverPerGram;
    return ZakatNumberFormatter.withCurrency(value);
  }
}

class _NisabValueRow extends StatelessWidget {
  const _NisabValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
        SizedBox(width: AppSize.p12),
        Text(
          value,
          textDirection: value == '—' ? null : TextDirection.ltr,
          style: AppTextStyles.font14W700Primary(context),
        ),
      ],
    );
  }
}

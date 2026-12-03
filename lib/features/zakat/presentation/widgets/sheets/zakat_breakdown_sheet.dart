import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_breakdown_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatBreakdownSheet extends StatelessWidget {
  const ZakatBreakdownSheet({required this.state, super.key});

  final ZakatReady state;

  @override
  Widget build(BuildContext context) {
    final rows = ZakatBreakdownBuilder.rows(state);
    return ZakatSheetScaffold(
      title: AppStrings.zakatBreakdownTitle,
      children: [
        Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSize.p8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        rows[i].label,
                        style: rows[i].isEmphasized
                            ? AppTextStyles.font14W700Primary(context)
                            : AppTextStyles.font14W500Secondary(context),
                      ),
                    ),
                    SizedBox(width: AppSize.p12),
                    Flexible(
                      child: Text(
                        rows[i].value,
                        textAlign: TextAlign.end,
                        textDirection: TextDirection.ltr,
                        style: rows[i].isEmphasized
                            ? AppTextStyles.font14W700Primary(context)
                            : rows[i].isNegative
                            ? AppTextStyles.font14W500Error(context)
                            : AppTextStyles.font14W500Primary(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < rows.length - 1)
                Divider(
                  height: AppSize.dividerThickness,
                  thickness: AppSize.dividerThickness,
                  color: context.color.dividerColor,
                ),
            ],
          ],
        ),
      ],
    );
  }
}

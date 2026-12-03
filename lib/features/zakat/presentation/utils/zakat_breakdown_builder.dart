import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';

class ZakatBreakdownRow {
  const ZakatBreakdownRow({
    required this.label,
    required this.value,
    this.isEmphasized = false,
    this.isNegative = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;
  final bool isNegative;
}

class ZakatBreakdownBuilder {
  const ZakatBreakdownBuilder._();

  static List<ZakatBreakdownRow> rows(ZakatReady state) {
    final entries = state.entries;
    final result = state.result;
    final rows = <ZakatBreakdownRow>[];

    if (entries.cash > 0) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatCash,
          value: ZakatNumberFormatter.withCurrency(entries.cash),
        ),
      );
    }
    if (entries.goldGrams > 0) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatGold,
          value: entries.countedGoldGrams > 0
              ? ZakatNumberFormatter.withCurrency(result.goldValue)
              : AppStrings.zakatJewelryNotCounted,
        ),
      );
    }
    if (entries.silverGrams > 0) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatSilver,
          value: ZakatNumberFormatter.withCurrency(result.silverValue),
        ),
      );
    }
    if (entries.tradeGoods > 0) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatTradeGoods,
          value: ZakatNumberFormatter.withCurrency(entries.tradeGoods),
        ),
      );
    }
    if (entries.debtsOwedToMe > 0) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatDebtsOwedToMe,
          value: ZakatNumberFormatter.withCurrency(entries.debtsOwedToMe),
        ),
      );
    }
    if (entries.debtsIOwe > 0) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatDebtsIOwe,
          value: '- ${ZakatNumberFormatter.withCurrency(entries.debtsIOwe)}',
          isNegative: true,
        ),
      );
    }

    final hasWealthRows = rows.isNotEmpty;
    if (hasWealthRows) {
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatBreakdownNet,
          value: ZakatNumberFormatter.withCurrency(result.netWealth),
        ),
      );
      if (result.nisabValue != null) {
        rows.add(
          ZakatBreakdownRow(
            label: AppStrings.zakatBreakdownNisab,
            value: ZakatNumberFormatter.withCurrency(result.nisabValue!),
          ),
        );
      }
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatBreakdownWealthDue,
          value: ZakatNumberFormatter.withCurrency(result.wealthDue),
        ),
      );
    }

    if (entries.hasCrop) {
      final kg =
          '${ZakatNumberFormatter.kg(result.cropDueKg)} ${AppStrings.zakatKg}';
      final value = result.isCropPriceMissing
          ? kg
          : '${ZakatNumberFormatter.withCurrency(result.cropDueMoney)} ($kg)';
      rows.add(
        ZakatBreakdownRow(
          label: AppStrings.zakatBreakdownCropDue,
          value: value,
        ),
      );
    }

    rows.add(
      ZakatBreakdownRow(
        label: AppStrings.zakatBreakdownTotal,
        value: ZakatNumberFormatter.withCurrency(result.total),
        isEmphasized: true,
      ),
    );

    return rows;
  }

  static String copyTotal(ZakatResultEntity result) =>
      result.total.round().toString();
}

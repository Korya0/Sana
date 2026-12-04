import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_segmented_control.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_switch_row.dart';

class ZakatGoldSheet extends StatefulWidget {
  const ZakatGoldSheet({
    required this.initialGrams,
    required this.initialKarat,
    required this.initialIsJewelry,
    required this.initialIncludeJewelry,
    required this.prices,
    required this.onGramsChanged,
    required this.onKaratChanged,
    required this.onIsJewelryChanged,
    required this.onIncludeJewelryChanged,
    super.key,
  });

  final double initialGrams;
  final GoldKarat initialKarat;
  final bool initialIsJewelry;
  final bool initialIncludeJewelry;
  final MetalPricesEntity? prices;
  final ValueChanged<String> onGramsChanged;
  final ValueChanged<GoldKarat> onKaratChanged;
  final ValueChanged<bool> onIsJewelryChanged;
  final ValueChanged<bool> onIncludeJewelryChanged;

  @override
  State<ZakatGoldSheet> createState() => _ZakatGoldSheetState();
}

class _ZakatGoldSheetState extends State<ZakatGoldSheet> {
  late final TextEditingController _gramsController;
  late GoldKarat _karat;
  late bool _isJewelry;
  late bool _includeJewelry;
  static const _parser = ZakatAmountParser();
  static bool _isAmountValid(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return false;
    final parsed = _parser.parse(value);
    return parsed != null && parsed > 0;
  }
  late bool _isValid;

  @override
  void initState() {
    super.initState();
    _gramsController = TextEditingController(text: _plain(widget.initialGrams));
    _karat = widget.initialKarat;
    _isJewelry = widget.initialIsJewelry;
    _includeJewelry = widget.initialIncludeJewelry;
    _isValid = _isAmountValid(_gramsController.text);
  }

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estimate = _estimateText();
    return ZakatSheetScaffold(
      title: AppStrings.zakatGold,
      isSaveEnabled: _isValid,
      children: [
        // Estimate
        Text(estimate, style: AppTextStyles.font14W500Secondary(context)),

        // Weight
        AppTextField(
          controller: _gramsController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: AppStrings.zakatWeightHint,
          label: AppStrings.zakatGoldWeight,
          inputFormatters: [
            ZakatDecimalInputFormatter(
              maxIntegerDigits: AppConstants.zakatWeightMaxDigits,
            ),
          ],
          onChanged: (value) {
            widget.onGramsChanged(value);
            final nextValid = _isAmountValid(value);
            if (nextValid != _isValid) {
              setState(() => _isValid = nextValid);
            } else {
              setState(() {});
            }
          },
          trailing: Text(
            AppStrings.zakatGrams,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),

        // Karat
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.zakatKarat,
              style: AppTextStyles.font14W700Primary(context),
            ),
            AppGap.h(AppSize.p8),
            ZakatSegmentedControl<GoldKarat>(
              selected: _karat,
              onChanged: (value) {
                setState(() => _karat = value);
                widget.onKaratChanged(value);
              },
              options: const [
                ZakatSegmentOption(value: GoldKarat.k21, label: '21'),
                ZakatSegmentOption(value: GoldKarat.k24, label: '24'),
                ZakatSegmentOption(value: GoldKarat.k18, label: '18'),
              ],
            ),
          ],
        ),

        // Type
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ZakatSegmentedControl<bool>(
              selected: _isJewelry,
              onChanged: (value) {
                setState(() => _isJewelry = value);
                widget.onIsJewelryChanged(value);
              },
              options: const [
                ZakatSegmentOption(value: false, label: AppStrings.zakatGold),
                ZakatSegmentOption(
                  value: true,
                  label: AppStrings.zakatJewelry,
                ),
              ],
            ),
            if (_isJewelry) ...[
              AppGap.h(AppSize.p12),
              Text(
                AppStrings.zakatJewelryHint,
                style: AppTextStyles.font12W500Secondary(context),
              ),
              AppGap.h(AppSize.p8),
              ZakatSwitchRow(
                title: AppStrings.zakatIncludeJewelry,
                value: _includeJewelry,
                onChanged: (value) {
                  setState(() => _includeJewelry = value);
                  widget.onIncludeJewelryChanged(value);
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  String _estimateText() {
    final grams = _parse(_gramsController.text);
    if (_isJewelry && !_includeJewelry) {
      return AppStrings.zakatJewelryNotCounted;
    }
    final prices = widget.prices;
    if (prices == null) return AppStrings.zakatPriceGoldMissing;
    final price = prices.priceFor(_karat);
    if (price <= 0) return AppStrings.zakatPriceGoldMissing;
    return AppStrings.zakatGoldEstimate(
      ZakatNumberFormatter.withCurrency(grams * price),
    );
  }

  static double _parse(String raw) {
    final normalized = raw
        .replaceAll('٬', '')
        .replaceAll(',', '')
        .replaceAll('٫', '.')
        .replaceAllMapped(
          RegExp('[٠-٩]'),
          (m) =>
              String.fromCharCode(m.group(0)!.codeUnitAt(0) - 0x0660 + 0x0030),
        );
    return double.tryParse(normalized) ?? 0;
  }

  static String _plain(double value) {
    if (value == 0) return '';
    final asInt = value == value.roundToDouble();
    if (asInt) return value.toInt().toString();
    var text = value.toString();
    if (text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      text = text.replaceAll(RegExp(r'\.$'), '');
    }
    return text;
  }
}


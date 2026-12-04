import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatSilverSheet extends StatefulWidget {
  const ZakatSilverSheet({
    required this.initialGrams,
    required this.prices,
    required this.onGramsChanged,
    super.key,
  });

  final double initialGrams;
  final MetalPricesEntity? prices;
  final ValueChanged<String> onGramsChanged;

  @override
  State<ZakatSilverSheet> createState() => _ZakatSilverSheetState();
}

class _ZakatSilverSheetState extends State<ZakatSilverSheet> {
  late final TextEditingController _gramsController;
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
    _isValid = _isAmountValid(_gramsController.text);
  }

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZakatSheetScaffold(
      title: AppStrings.zakatSilver,
      isSaveEnabled: _isValid,
      children: [
        // Estimate
        Text(
          _estimateText(),
          style: AppTextStyles.font14W500Secondary(context),
        ),

        // Weight
        AppTextField(
          controller: _gramsController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: AppStrings.zakatWeightHint,
          label: AppStrings.zakatSilverWeight,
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
      ],
    );
  }

  String _estimateText() {
    final grams = _parse(_gramsController.text);
    final prices = widget.prices;
    if (prices == null || prices.silverPerGram <= 0) {
      return AppStrings.zakatPriceSilverMissing;
    }
    return AppStrings.zakatSilverEstimate(
      ZakatNumberFormatter.withCurrency(grams * prices.silverPerGram),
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


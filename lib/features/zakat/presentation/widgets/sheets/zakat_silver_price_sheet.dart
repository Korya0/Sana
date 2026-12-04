import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatSilverPriceSheet extends StatefulWidget {
  const ZakatSilverPriceSheet({
    required this.prices,
    required this.onUpdatePrice,
    super.key,
  });

  final MetalPricesEntity? prices;
  final void Function(MetalPriceField field, String value) onUpdatePrice;

  @override
  State<ZakatSilverPriceSheet> createState() => _ZakatSilverPriceSheetState();
}

class _ZakatSilverPriceSheetState extends State<ZakatSilverPriceSheet> {
  late final TextEditingController _silver;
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
    final initial = _plain(widget.prices?.silverPerGram);
    _silver = TextEditingController(text: initial);
    _isValid = _isAmountValid(initial);
  }

  @override
  void dispose() {
    _silver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZakatSheetScaffold(
      title: AppStrings.zakatSilver,
      isSaveEnabled: _isValid,
      children: [
        AppTextField(
          controller: _silver,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          label: AppStrings.zakatPriceSilver,
          hint: AppStrings.zakatPricePerGram,
          inputFormatters: [
            ZakatDecimalInputFormatter(
              maxIntegerDigits: AppConstants.zakatPriceMaxDigits,
            ),
          ],
          onChanged: (v) {
            widget.onUpdatePrice(MetalPriceField.silver, v);
            final nextValid = _isAmountValid(v);
            if (nextValid != _isValid) {
              setState(() => _isValid = nextValid);
            }
          },
          trailing: Text(
            AppStrings.zakatCurrency,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
      ],
    );
  }

  static String _plain(double? value) {
    if (value == null || value == 0) return '';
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


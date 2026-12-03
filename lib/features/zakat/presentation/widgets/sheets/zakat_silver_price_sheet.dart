import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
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

  @override
  void initState() {
    super.initState();
    _silver = TextEditingController(text: _plain(widget.prices?.silverPerGram));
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
          onChanged: (v) => widget.onUpdatePrice(MetalPriceField.silver, v),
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

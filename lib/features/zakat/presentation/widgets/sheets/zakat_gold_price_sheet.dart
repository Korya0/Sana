import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatGoldPriceSheet extends StatefulWidget {
  const ZakatGoldPriceSheet({
    required this.prices,
    required this.onUpdatePrice,
    super.key,
  });

  final MetalPricesEntity? prices;
  final void Function(MetalPriceField field, String value) onUpdatePrice;

  @override
  State<ZakatGoldPriceSheet> createState() => _ZakatGoldPriceSheetState();
}

class _ZakatGoldPriceSheetState extends State<ZakatGoldPriceSheet> {
  late final TextEditingController _gold24;
  late final TextEditingController _gold21;
  late final TextEditingController _gold18;

  @override
  void initState() {
    super.initState();
    final p = widget.prices;
    _gold24 = TextEditingController(text: _plain(p?.gold24PerGram));
    _gold21 = TextEditingController(text: _plain(p?.gold21PerGram));
    _gold18 = TextEditingController(text: _plain(p?.gold18PerGram));
  }

  @override
  void dispose() {
    _gold24.dispose();
    _gold21.dispose();
    _gold18.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZakatSheetScaffold(
      title: AppStrings.zakatGold,
      children: [
        _field(
          context,
          controller: _gold24,
          label: AppStrings.zakatPriceGold24,
          field: MetalPriceField.gold24,
          autofocus: true,
        ),
        _field(
          context,
          controller: _gold21,
          label: AppStrings.zakatPriceGold21,
          field: MetalPriceField.gold21,
        ),
        _field(
          context,
          controller: _gold18,
          label: AppStrings.zakatPriceGold18,
          field: MetalPriceField.gold18,
        ),
      ],
    );
  }

  Widget _field(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required MetalPriceField field,
    bool autofocus = false,
  }) {
    return AppTextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      label: label,
      hint: AppStrings.zakatPricePerGram,
      inputFormatters: [
        ZakatDecimalInputFormatter(
          maxIntegerDigits: AppConstants.zakatPriceMaxDigits,
        ),
      ],
      onChanged: (v) => widget.onUpdatePrice(field, v),
      trailing: Text(
        AppStrings.zakatCurrency,
        style: AppTextStyles.font14W500Secondary(context),
      ),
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

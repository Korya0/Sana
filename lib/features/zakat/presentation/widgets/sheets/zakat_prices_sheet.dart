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

class ZakatPricesSheet extends StatefulWidget {
  const ZakatPricesSheet({
    required this.prices,
    required this.onUpdatePrice,
    super.key,
  });

  final MetalPricesEntity? prices;
  final void Function(MetalPriceField field, String value) onUpdatePrice;

  @override
  State<ZakatPricesSheet> createState() => _ZakatPricesSheetState();
}

class _ZakatPricesSheetState extends State<ZakatPricesSheet> {
  late final TextEditingController _gold24;
  late final TextEditingController _gold21;
  late final TextEditingController _gold18;
  late final TextEditingController _silver;
  static const _parser = ZakatAmountParser();
  static bool _isAmountValid(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return false;
    final parsed = _parser.parse(value);
    return parsed != null && parsed > 0;
  }
  late bool _isGold24Valid;
  late bool _isGold21Valid;
  late bool _isGold18Valid;
  late bool _isSilverValid;

  @override
  void initState() {
    super.initState();
    final p = widget.prices;
    final v24 = _plain(p?.gold24PerGram);
    final v21 = _plain(p?.gold21PerGram);
    final v18 = _plain(p?.gold18PerGram);
    final vs = _plain(p?.silverPerGram);
    _gold24 = TextEditingController(text: v24);
    _gold21 = TextEditingController(text: v21);
    _gold18 = TextEditingController(text: v18);
    _silver = TextEditingController(text: vs);
    _isGold24Valid = _isAmountValid(v24);
    _isGold21Valid = _isAmountValid(v21);
    _isGold18Valid = _isAmountValid(v18);
    _isSilverValid = _isAmountValid(vs);
  }

  bool get _isSaveEnabled =>
      _isGold24Valid && _isGold21Valid && _isGold18Valid && _isSilverValid;

  @override
  void dispose() {
    _gold24.dispose();
    _gold21.dispose();
    _gold18.dispose();
    _silver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZakatSheetScaffold(
      title: AppStrings.zakatPricesTitle,
      isSaveEnabled: _isSaveEnabled,
      children: [
        _field(
          context,
          controller: _gold24,
          label: AppStrings.zakatPriceGold24,
          autofocus: true,
          onChanged: (v) {
            widget.onUpdatePrice(MetalPriceField.gold24, v);
            final nextValid = _isAmountValid(v);
            if (nextValid != _isGold24Valid) setState(() => _isGold24Valid = nextValid);
          },
        ),
        _field(
          context,
          controller: _gold21,
          label: AppStrings.zakatPriceGold21,
          onChanged: (v) {
            widget.onUpdatePrice(MetalPriceField.gold21, v);
            final nextValid = _isAmountValid(v);
            if (nextValid != _isGold21Valid) setState(() => _isGold21Valid = nextValid);
          },
        ),
        _field(
          context,
          controller: _gold18,
          label: AppStrings.zakatPriceGold18,
          onChanged: (v) {
            widget.onUpdatePrice(MetalPriceField.gold18, v);
            final nextValid = _isAmountValid(v);
            if (nextValid != _isGold18Valid) setState(() => _isGold18Valid = nextValid);
          },
        ),
        _field(
          context,
          controller: _silver,
          label: AppStrings.zakatPriceSilver,
          onChanged: (v) {
            widget.onUpdatePrice(MetalPriceField.silver, v);
            final nextValid = _isAmountValid(v);
            if (nextValid != _isSilverValid) setState(() => _isSilverValid = nextValid);
          },
        ),
      ],
    );
  }

  Widget _field(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required ValueChanged<String> onChanged,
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
      onChanged: onChanged,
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

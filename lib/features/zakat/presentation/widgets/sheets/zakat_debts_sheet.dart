import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';

class ZakatDebtsSheet extends StatefulWidget {
  const ZakatDebtsSheet({
    required this.initialOwedToMe,
    required this.initialIOwe,
    required this.onOwedToMeChanged,
    required this.onIOweChanged,
    super.key,
  });

  final String initialOwedToMe;
  final String initialIOwe;
  final ValueChanged<String> onOwedToMeChanged;
  final ValueChanged<String> onIOweChanged;

  @override
  State<ZakatDebtsSheet> createState() => _ZakatDebtsSheetState();
}

class _ZakatDebtsSheetState extends State<ZakatDebtsSheet> {
  late final TextEditingController _owedToMeController;
  late final TextEditingController _iOweController;
  static const _parser = ZakatAmountParser();
  static bool _isAmountValid(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return false;
    final parsed = _parser.parse(value);
    return parsed != null && parsed > 0;
  }
  late bool _isOwedToMeValid;
  late bool _isIOweValid;

  @override
  void initState() {
    super.initState();
    _owedToMeController = TextEditingController(text: widget.initialOwedToMe);
    _iOweController = TextEditingController(text: widget.initialIOwe);
    _isOwedToMeValid = _isAmountValid(widget.initialOwedToMe);
    _isIOweValid = _isAmountValid(widget.initialIOwe);
  }

  bool get _isSaveEnabled => _isOwedToMeValid && _isIOweValid;

  @override
  void dispose() {
    _owedToMeController.dispose();
    _iOweController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZakatSheetScaffold(
      title: AppStrings.zakatDebts,
      isSaveEnabled: _isSaveEnabled,
      children: [
        _AmountField(
          label: AppStrings.zakatDebtsOwedToMe,
          controller: _owedToMeController,
          autofocus: true,
          onChanged: (value) {
            widget.onOwedToMeChanged(value);
            final nextValid = _isAmountValid(value);
            if (nextValid != _isOwedToMeValid) {
              setState(() => _isOwedToMeValid = nextValid);
            }
          },
        ),
        _AmountField(
          label: AppStrings.zakatDebtsIOwe,
          controller: _iOweController,
          onChanged: (value) {
            widget.onIOweChanged(value);
            final nextValid = _isAmountValid(value);
            if (nextValid != _isIOweValid) {
              setState(() => _isIOweValid = nextValid);
            }
          },
        ),
      ],
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.font14W500Primary(context)),
        AppGap.h(AppSize.p8),
        AppTextField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: AppStrings.zakatAmountHint,
          inputFormatters: [
            ZakatDecimalInputFormatter(
              maxIntegerDigits: AppConstants.zakatAmountMaxDigits,
            ),
          ],
          onChanged: onChanged,
          trailing: Text(
            AppStrings.zakatCurrency,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),
      ],
    );
  }
}


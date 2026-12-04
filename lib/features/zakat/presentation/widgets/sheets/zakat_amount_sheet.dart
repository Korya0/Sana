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

class ZakatAmountSheet extends StatefulWidget {
  const ZakatAmountSheet({
    required this.title,
    required this.initialValue,
    required this.onChanged,
    this.hintText,
    this.helperText,
    super.key,
  });

  final String title;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? hintText;
  final String? helperText;

  @override
  State<ZakatAmountSheet> createState() => _ZakatAmountSheetState();
}

class _ZakatAmountSheetState extends State<ZakatAmountSheet> {
  late final TextEditingController _controller;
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
    _controller = TextEditingController(text: widget.initialValue);
    _isValid = _isAmountValid(widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZakatSheetScaffold(
      title: widget.title,
      isSaveEnabled: _isValid,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              hint: widget.hintText ?? AppStrings.zakatAmountHint,
              inputFormatters: [
                ZakatDecimalInputFormatter(
                  maxIntegerDigits: AppConstants.zakatAmountMaxDigits,
                ),
              ],
              onChanged: (value) {
                widget.onChanged(value);
                final nextValid = _isAmountValid(value);
                if (nextValid != _isValid) {
                  setState(() => _isValid = nextValid);
                }
              },
              trailing: Text(
                AppStrings.zakatCurrency,
                style: AppTextStyles.font14W500Secondary(context),
              ),
            ),
            if (widget.helperText != null) ...[
              AppGap.h(AppSize.p8),
              Text(
                widget.helperText!,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ],
        ),
      ],
    );
  }
}


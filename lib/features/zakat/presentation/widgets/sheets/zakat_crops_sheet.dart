import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_segmented_control.dart';

class ZakatCropsSheet extends StatefulWidget {
  const ZakatCropsSheet({
    required this.initialKg,
    required this.initialIrrigation,
    required this.initialPricePerKg,
    required this.onKgChanged,
    required this.onIrrigationChanged,
    required this.onPricePerKgChanged,
    super.key,
  });

  final double initialKg;
  final IrrigationType initialIrrigation;
  final double initialPricePerKg;
  final ValueChanged<String> onKgChanged;
  final ValueChanged<IrrigationType> onIrrigationChanged;
  final ValueChanged<String> onPricePerKgChanged;

  @override
  State<ZakatCropsSheet> createState() => _ZakatCropsSheetState();
}

class _ZakatCropsSheetState extends State<ZakatCropsSheet> {
  late final TextEditingController _kgController;
  late final TextEditingController _priceController;
  late IrrigationType _irrigation;
  static const _parser = ZakatAmountParser();
  static bool _isAmountValid(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return false;
    final parsed = _parser.parse(value);
    return parsed != null && parsed > 0;
  }
  late bool _isKgValid;
  late bool _isPriceValid;

  @override
  void initState() {
    super.initState();
    _kgController = TextEditingController(text: _plain(widget.initialKg));
    _priceController = TextEditingController(
      text: _plain(widget.initialPricePerKg),
    );
    _irrigation = widget.initialIrrigation;
    _isKgValid = _isAmountValid(_kgController.text);
    _isPriceValid = _isAmountValid(_priceController.text);
  }

  bool get _isSaveEnabled => _isKgValid && _isPriceValid;

  @override
  void dispose() {
    _kgController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _resultText();
    return ZakatSheetScaffold(
      title: AppStrings.zakatCrops,
      isSaveEnabled: _isSaveEnabled,
      children: [
        // Estimate
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result.text,
              style: AppTextStyles.font14W500Secondary(context),
            ),
            if (result.belowNisab) ...[
              AppGap.h(AppSize.p8),
              Text(
                AppStrings.zakatCropBelowNisab,
                style: AppTextStyles.font12W500Secondary(
                  context,
                ).copyWith(color: context.color.errorText),
              ),
            ],
          ],
        ),

        // Weight
        AppTextField(
          controller: _kgController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: AppStrings.zakatWeightHint,
          label: AppStrings.zakatCropWeight,
          inputFormatters: [
            ZakatDecimalInputFormatter(
              maxIntegerDigits: AppConstants.zakatWeightMaxDigits,
            ),
          ],
          onChanged: (value) {
            widget.onKgChanged(value);
            final nextValid = _isAmountValid(value);
            if (nextValid != _isKgValid) {
              setState(() => _isKgValid = nextValid);
            } else {
              setState(() {});
            }
          },
          trailing: Text(
            AppStrings.zakatKg,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ),

        // Irrigation
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.zakatCropIrrigation,
              style: AppTextStyles.font14W700Primary(context),
            ),
            AppGap.h(AppSize.p8),
            ZakatSegmentedControl<IrrigationType>(
              selected: _irrigation,
              onChanged: (value) {
                setState(() => _irrigation = value);
                widget.onIrrigationChanged(value);
              },
              options: const [
                ZakatSegmentOption(
                  value: IrrigationType.rain,
                  label: AppStrings.zakatIrrigationRain,
                ),
                ZakatSegmentOption(
                  value: IrrigationType.paid,
                  label: AppStrings.zakatIrrigationPaid,
                ),
              ],
            ),
          ],
        ),

        // Price
        AppTextField(
          controller: _priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: AppStrings.zakatPriceHint,
          label: AppStrings.zakatCropPrice,
          inputFormatters: [
            ZakatDecimalInputFormatter(
              maxIntegerDigits: AppConstants.zakatPriceMaxDigits,
            ),
          ],
          onChanged: (value) {
            widget.onPricePerKgChanged(value);
            final nextValid = _isAmountValid(value);
            if (nextValid != _isPriceValid) {
              setState(() => _isPriceValid = nextValid);
            } else {
              setState(() {});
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

  _CropResult _resultText() {
    final kg = _parse(_kgController.text);
    final price = _parse(_priceController.text);
    final rate = _irrigation == IrrigationType.rain
        ? AppConstants.zakatCropRainRate
        : AppConstants.zakatCropPaidRate;
    final dueKg = kg * rate;
    final kgText = '${ZakatNumberFormatter.kg(dueKg)} ${AppStrings.zakatKg}';
    final belowNisab = kg > 0 && kg < AppConstants.zakatCropNisabKg;
    if (price > 0) {
      final dueMoney = _ceilToPound(dueKg * price);
      return _CropResult(
        text: AppStrings.zakatCropEstimate(
          kgText,
          ZakatNumberFormatter.withCurrency(dueMoney),
        ),
        belowNisab: belowNisab,
      );
    }
    return _CropResult(
      text: AppStrings.zakatCropEstimateKg(kgText),
      belowNisab: belowNisab,
    );
  }

  static double _ceilToPound(double value) {
    if (value <= 0) return 0;
    return (value - AppConstants.zakatRoundingEpsilon).ceilToDouble();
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

class _CropResult {
  const _CropResult({required this.text, required this.belowNisab});

  final String text;
  final bool belowNisab;
}


import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_status_tone.dart';

class ZakatStatus {
  const ZakatStatus({required this.message, required this.tone});

  final String message;
  final ZakatStatusTone tone;
}

class ZakatStatusBuilder {
  const ZakatStatusBuilder._();

  static ZakatStatus build(ZakatReady state) {
    final result = state.result;
    final hasWealthInputs = state.entries.hasWealthInputs;

    if (state.prices == null || result.isNisabMissing) {
      if (hasWealthInputs) {
        return const ZakatStatus(
          message: AppStrings.zakatStatusMissingPrices,
          tone: ZakatStatusTone.warning,
        );
      }
    }

    if (result.isBelowNisab) {
      return const ZakatStatus(
        message: AppStrings.zakatStatusBelowNisab,
        tone: ZakatStatusTone.warning,
      );
    }

    if (hasWealthInputs &&
        !result.isNisabMissing &&
        !result.isBelowNisab &&
        result.netWealth > 0) {
      return const ZakatStatus(
        message: AppStrings.zakatStatusDue,
        tone: ZakatStatusTone.success,
      );
    }

    if (result.isDebtExceedsWealth) {
      return const ZakatStatus(
        message: AppStrings.zakatStatusDebtExceeds,
        tone: ZakatStatusTone.warning,
      );
    }

    if (state.entries.hasCrop && result.isCropBelowNisab) {
      return const ZakatStatus(
        message: AppStrings.zakatStatusCropBelowNisab,
        tone: ZakatStatusTone.warning,
      );
    }

    if (state.entries.hasCrop && result.isCropPriceMissing) {
      return const ZakatStatus(
        message: AppStrings.zakatStatusCropPriceMissing,
        tone: ZakatStatusTone.warning,
      );
    }

    if (state.entries.hasCrop && !result.isCropBelowNisab) {
      return const ZakatStatus(
        message: AppStrings.zakatStatusCropDue,
        tone: ZakatStatusTone.success,
      );
    }

    return const ZakatStatus(message: '', tone: ZakatStatusTone.normal);
  }
}

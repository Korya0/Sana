import 'package:flutter/widgets.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_amount_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_breakdown_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_crops_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_debts_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_gold_price_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_gold_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_help_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_info_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_nisab_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_prices_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_silver_price_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_silver_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_actions.dart';

class ZakatSheetLauncher {
  const ZakatSheetLauncher._();

  static Future<void> openCash(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatAmountSheet(
        title: AppStrings.zakatCash,
        initialValue: ZakatNumberFormatter.plain(state.entries.cash),
        onChanged: actions.updateCash,
      ),
    );
  }

  static Future<void> openTradeGoods(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatAmountSheet(
        title: AppStrings.zakatTradeGoods,
        initialValue: ZakatNumberFormatter.plain(state.entries.tradeGoods),
        onChanged: actions.updateTradeGoods,
      ),
    );
  }

  static Future<void> openDebts(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatDebtsSheet(
        initialOwedToMe: ZakatNumberFormatter.plain(state.entries.debtsOwedToMe),
        initialIOwe: ZakatNumberFormatter.plain(state.entries.debtsIOwe),
        onOwedToMeChanged: actions.updateDebtsOwedToMe,
        onIOweChanged: actions.updateDebtsIOwe,
      ),
    );
  }

  static Future<void> openGold(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatGoldSheet(
        initialGrams: state.entries.goldGrams,
        initialKarat: state.entries.goldKarat,
        initialIsJewelry: state.entries.goldIsJewelry,
        initialIncludeJewelry: state.entries.includeJewelry,
        prices: state.prices,
        onGramsChanged: actions.updateGoldGrams,
        onKaratChanged: actions.updateGoldKarat,
        onIsJewelryChanged: actions.setGoldIsJewelry,
        onIncludeJewelryChanged: actions.setIncludeJewelry,
      ),
    );
  }

  static Future<void> openSilver(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatSilverSheet(
        initialGrams: state.entries.silverGrams,
        prices: state.prices,
        onGramsChanged: actions.updateSilverGrams,
      ),
    );
  }

  static Future<void> openCrops(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatCropsSheet(
        initialKg: state.entries.cropKg,
        initialIrrigation: state.entries.cropIrrigation,
        initialPricePerKg: state.entries.cropPricePerKg,
        onKgChanged: actions.updateCropKg,
        onIrrigationChanged: actions.updateCropIrrigation,
        onPricePerKgChanged: actions.updateCropPricePerKg,
      ),
    );
  }

  static Future<void> openPrices(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatPricesSheet(
        prices: state.prices,
        onUpdatePrice: actions.updateMetalPrice,
      ),
    );
  }

  static Future<void> openGoldPrices(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatGoldPriceSheet(
        prices: state.prices,
        onUpdatePrice: actions.updateMetalPrice,
      ),
    );
  }

  static Future<void> openSilverPrice(
    BuildContext context, {
    required ZakatReady state,
    required ZakatViewActions actions,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatSilverPriceSheet(
        prices: state.prices,
        onUpdatePrice: actions.updateMetalPrice,
      ),
    );
  }

  static Future<void> openBreakdown(
    BuildContext context, {
    required ZakatReady state,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatBreakdownSheet(state: state),
    );
  }

  static Future<void> openInfo(
    BuildContext context, {
    required ZakatInfoTopic topic,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatInfoSheet(topic: topic),
    );
  }

  static Future<void> openHelp(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      child: const ZakatHelpSheet(),
    );
  }

  static Future<void> openNisab(
    BuildContext context, {
    required ZakatReady state,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      child: ZakatNisabSheet(prices: state.prices),
    );
  }
}

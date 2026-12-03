import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_actions.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_content.dart';

import 'zakat_widget_harness.dart';

void main() {
  testWidgets('renders summary card and zakat items section for ready state', (
    tester,
  ) async {
    final state = _readyState();

    await pumpZakatWidget(
      tester,
      CustomScrollView(
        slivers: [
          ZakatViewContent(state: state, actions: ZakatViewActions.noop()),
        ],
      ),
      size: const Size(400, 1200),
    );

    expect(find.text(AppStrings.zakatTotalLabel), findsOneWidget);
    expect(find.text(AppStrings.zakatPricesTitle), findsOneWidget);
    expect(find.text(AppStrings.zakatNisabTitle), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(AppStrings.zakatItemsSection),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(AppStrings.zakatItemsSection), findsOneWidget);
    expect(find.text(AppStrings.zakatCash), findsWidgets);
    expect(find.text(AppStrings.zakatGold), findsWidgets);
    expect(find.text(AppStrings.zakatSilver), findsWidgets);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.zakatCrops), findsWidgets);
  });

  testWidgets('refresh and nisab actions are called through actions', (
    tester,
  ) async {
    final state = _readyState();
    var refreshCalled = false;
    NisabBasis? changedBasis;

    await pumpZakatWidget(
      tester,
      CustomScrollView(
        slivers: [
          ZakatViewContent(
            state: state,
            actions: ZakatViewActions(
              updateCash: (_) {},
              updateTradeGoods: (_) {},
              updateDebtsOwedToMe: (_) {},
              updateDebtsIOwe: (_) {},
              updateGoldGrams: (_) {},
              updateSilverGrams: (_) {},
              updateCropKg: (_) {},
              updateCropPricePerKg: (_) {},
              updateGoldKarat: (_) {},
              setGoldIsJewelry: (_) {},
              setIncludeJewelry: (_) {},
              updateCropIrrigation: (_) {},
              setNisabBasis: (basis) => changedBasis = basis,
              refreshPrices: () async => refreshCalled = true,
              updateMetalPrice: (_, _) {},
            ),
          ),
        ],
      ),
      size: const Size(400, 1200),
    );

    await tester.tap(find.text(AppStrings.zakatRefresh));
    await tester.pumpAndSettle();
    expect(refreshCalled, isTrue);

    await tester.tap(find.text(AppStrings.zakatNisabSilver));
    await tester.pumpAndSettle();
    expect(changedBasis, NisabBasis.silver);
  });

  testWidgets('320 width + textScale 1.5 has no overflow', (tester) async {
    final state = _readyState();

    await pumpZakatWidget(
      tester,
      CustomScrollView(
        slivers: [
          ZakatViewContent(state: state, actions: ZakatViewActions.noop()),
        ],
      ),
      size: const Size(320, 900),
      textScale: 1.5,
    );

    expect(tester.takeException(), isNull);
  });
}

ZakatReady _readyState() => ZakatReady(
  entries: const ZakatEntriesEntity(
    cash: 10000,
    goldGrams: 100,
    silverGrams: 500,
    tradeGoods: 5000,
    debtsOwedToMe: 2000,
    debtsIOwe: 1000,
    cropKg: 700,
    cropPricePerKg: 10,
  ),
  prices: MetalPricesEntity(
    gold24PerGram: 5000,
    gold21PerGram: 4375,
    gold18PerGram: 3750,
    silverPerGram: 60,
    updatedAt: DateTime(2026, 1, 1),
    source: MetalPriceSource.live,
  ),
  result: const ZakatResultEntity(
    goldValue: 437500,
    silverValue: 30000,
    assets: 489500,
    netWealth: 488500,
    nisabValue: 371875,
    wealthDue: 12213,
    cropDueKg: 70,
    cropDueMoney: 700,
    total: 12913,
  ),
);

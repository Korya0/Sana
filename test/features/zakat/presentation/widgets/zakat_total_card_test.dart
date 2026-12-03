import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_status_tone.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_status_builder.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_summary_card.dart';

import 'zakat_widget_harness.dart';

void main() {
  MetalPricesEntity prices() => MetalPricesEntity(
    gold24PerGram: 8000,
    gold21PerGram: 7000,
    gold18PerGram: 6000,
    silverPerGram: 100,
    updatedAt: DateTime(2026, 12, 1),
    source: MetalPriceSource.live,
  );

  testWidgets('hides copy and breakdown when total is zero', (tester) async {
    var copied = false;
    var opened = false;

    await pumpZakatWidget(
      tester,
      SingleChildScrollView(
        child: ZakatSummaryCard(
          prices: prices(),
          isRefreshingPrices: false,
          nisabBasis: NisabBasis.gold,
          nisabValue: 595000,
          result: const ZakatResultEntity(total: 0, nisabValue: 595000),
          status: const ZakatStatus(
            message: AppStrings.zakatStatusIdle,
            tone: ZakatStatusTone.normal,
          ),
          onRefreshPrices: () async {},
          onEditGoldPrices: () {},
          onEditSilverPrice: () {},
          onNisabBasisChanged: (_) {},
          onCopy: () => copied = true,
          onBreakdown: () => opened = true,
        ),
      ),
    );

    expect(find.byTooltip(AppStrings.zakatCopyTotal), findsNothing);
    expect(find.text(AppStrings.zakatTotalTapHint), findsNothing);

    await tester.tap(find.text(AppStrings.zakatTotalLabel));
    await tester.pump();

    expect(copied, isFalse);
    expect(opened, isFalse);
  });

  testWidgets('shows copy and breakdown when total is positive', (
    tester,
  ) async {
    var copied = false;
    var opened = false;

    await pumpZakatWidget(
      tester,
      SingleChildScrollView(
        child: ZakatSummaryCard(
          prices: prices(),
          isRefreshingPrices: false,
          nisabBasis: NisabBasis.gold,
          nisabValue: 595000,
          result: const ZakatResultEntity(
            total: 2500,
            wealthDue: 2500,
            nisabValue: 595000,
          ),
          status: const ZakatStatus(
            message: AppStrings.zakatStatusDue,
            tone: ZakatStatusTone.success,
          ),
          onRefreshPrices: () async {},
          onEditGoldPrices: () {},
          onEditSilverPrice: () {},
          onNisabBasisChanged: (_) {},
          onCopy: () => copied = true,
          onBreakdown: () => opened = true,
        ),
      ),
    );

    expect(find.byTooltip(AppStrings.zakatCopyTotal), findsOneWidget);
    expect(find.text(AppStrings.zakatTotalTapHint), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.zakatCopyTotal));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('2,500').first);
    await tester.pumpAndSettle();

    expect(copied, isTrue);
    expect(opened, isTrue);
  });

  testWidgets('refresh and nisab callbacks fire', (tester) async {
    var refreshed = false;
    NisabBasis? changed;

    await pumpZakatWidget(
      tester,
      SingleChildScrollView(
        child: ZakatSummaryCard(
          prices: prices(),
          isRefreshingPrices: false,
          nisabBasis: NisabBasis.gold,
          nisabValue: 595000,
          result: const ZakatResultEntity(total: 0, nisabValue: 595000),
          status: const ZakatStatus(
            message: AppStrings.zakatStatusIdle,
            tone: ZakatStatusTone.normal,
          ),
          onRefreshPrices: () async => refreshed = true,
          onEditGoldPrices: () {},
          onEditSilverPrice: () {},
          onNisabBasisChanged: (b) => changed = b,
          onCopy: () {},
          onBreakdown: () {},
        ),
      ),
    );

    await tester.tap(find.text(AppStrings.zakatRefresh));
    await tester.pumpAndSettle();
    expect(refreshed, isTrue);

    await tester.tap(find.text(AppStrings.zakatNisabSilver));
    await tester.pumpAndSettle();
    expect(changed, NisabBasis.silver);
  });

  testWidgets(
    'handles long amount at 320 and text scale 1.5 without overflow',
    (tester) async {
      await pumpZakatWidget(
        tester,
        SingleChildScrollView(
          child: ZakatSummaryCard(
            prices: prices(),
            isRefreshingPrices: false,
            nisabBasis: NisabBasis.gold,
            nisabValue: 595000,
            result: const ZakatResultEntity(
              total: 123456789,
              wealthDue: 123456789,
              nisabValue: 595000,
            ),
            status: const ZakatStatus(
              message: AppStrings.zakatStatusDue,
              tone: ZakatStatusTone.success,
            ),
            onRefreshPrices: () async {},
            onEditGoldPrices: () {},
            onEditSilverPrice: () {},
            onNisabBasisChanged: (_) {},
              onCopy: () {},
            onBreakdown: () {},
          ),
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );

      expect(find.textContaining('123'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}

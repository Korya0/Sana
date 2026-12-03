import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_amount_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_crops_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_gold_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_silver_sheet.dart';

import '../zakat_widget_harness.dart';

void main() {
  MetalPricesEntity prices() => MetalPricesEntity(
    gold24PerGram: 8000,
    gold21PerGram: 7000,
    gold18PerGram: 6000,
    silverPerGram: 100,
    updatedAt: DateTime(2026, 12, 1),
    source: MetalPriceSource.live,
  );

  testWidgets('amount sheet renders, calls onChanged, and closes with done', (
    tester,
  ) async {
    String? changed;
    await pumpZakatWidget(
      tester,
      Builder(
        builder: (context) => ZakatAmountSheet(
          title: AppStrings.zakatCash,
          initialValue: '100',
          onChanged: (v) => changed = v,
        ),
      ),
    );

    expect(find.text(AppStrings.zakatCash), findsOneWidget);
    expect(find.text(AppStrings.zakatDone), findsOneWidget);

    await tester.enterText(find.byType(TextField), '250');
    await tester.pump();
    expect(changed, '250');

    await tester.tap(find.text(AppStrings.zakatDone));
    await tester.pumpAndSettle();
  });

  testWidgets('gold sheet shows estimate and jewelry toggle', (tester) async {
    bool? isJewelry;
    bool? includeJewelry;

    await pumpZakatWidget(
      tester,
      SingleChildScrollView(
        child: ZakatGoldSheet(
          initialGrams: 10,
          initialKarat: GoldKarat.k21,
          initialIsJewelry: false,
          initialIncludeJewelry: false,
          prices: prices(),
          onGramsChanged: (_) {},
          onKaratChanged: (_) {},
          onIsJewelryChanged: (v) => isJewelry = v,
          onIncludeJewelryChanged: (v) => includeJewelry = v,
        ),
      ),
    );

    expect(find.textContaining('70,000'), findsOneWidget);
    await tester.tap(find.text(AppStrings.zakatJewelry));
    await tester.pumpAndSettle();
    expect(isJewelry, isTrue);
    expect(find.text(AppStrings.zakatJewelryNotCounted), findsOneWidget);

    await tester.ensureVisible(find.text(AppStrings.zakatIncludeJewelry));
    await tester.tap(find.text(AppStrings.zakatIncludeJewelry));
    await tester.pumpAndSettle();
    expect(includeJewelry, isTrue);
  });

  testWidgets('gold sheet shows missing-price hint when prices missing', (
    tester,
  ) async {
    await pumpZakatWidget(
      tester,
      ZakatGoldSheet(
        initialGrams: 10,
        initialKarat: GoldKarat.k21,
        initialIsJewelry: false,
        initialIncludeJewelry: false,
        prices: null,
        onGramsChanged: (_) {},
        onKaratChanged: (_) {},
        onIsJewelryChanged: (_) {},
        onIncludeJewelryChanged: (_) {},
      ),
    );

    expect(find.text(AppStrings.zakatPriceGoldMissing), findsOneWidget);
  });

  testWidgets('silver sheet shows estimate and missing hint', (tester) async {
    await pumpZakatWidget(
      tester,
      ZakatSilverSheet(
        initialGrams: 10,
        prices: prices(),
        onGramsChanged: (_) {},
      ),
    );
    expect(find.textContaining('1,000'), findsOneWidget);

    await pumpZakatWidget(
      tester,
      ZakatSilverSheet(
        initialGrams: 10,
        prices: null,
        onGramsChanged: (_) {},
      ),
    );
    expect(find.text(AppStrings.zakatPriceSilverMissing), findsOneWidget);
  });

  testWidgets('crops sheet updates kg/money and shows below-nisab notice', (
    tester,
  ) async {
    IrrigationType? irrigation;
    await pumpZakatWidget(
      tester,
      SingleChildScrollView(
        child: ZakatCropsSheet(
          initialKg: 500,
          initialIrrigation: IrrigationType.rain,
          initialPricePerKg: 0,
          onKgChanged: (_) {},
          onIrrigationChanged: (v) => irrigation = v,
          onPricePerKgChanged: (_) {},
        ),
      ),
    );

    expect(find.textContaining('50'), findsWidgets);
    expect(find.text(AppStrings.zakatCropBelowNisab), findsOneWidget);

    await tester.tap(find.text(AppStrings.zakatIrrigationPaid));
    await tester.pumpAndSettle();
    expect(irrigation, IrrigationType.paid);
    expect(find.textContaining('25'), findsWidgets);

    await tester.enterText(find.byType(TextField).last, '10');
    await tester.pump();
    expect(find.textContaining('ج.م'), findsWidgets);
  });

  testWidgets('item sheets survive 320 width and 1.5 text scale', (
    tester,
  ) async {
    await pumpZakatWidget(
      tester,
      SingleChildScrollView(
        child: ZakatGoldSheet(
          initialGrams: 10,
          initialKarat: GoldKarat.k21,
          initialIsJewelry: true,
          initialIncludeJewelry: true,
          prices: prices(),
          onGramsChanged: (_) {},
          onKaratChanged: (_) {},
          onIsJewelryChanged: (_) {},
          onIncludeJewelryChanged: (_) {},
        ),
      ),
      size: const Size(320, 640),
      textScale: 1.5,
    );

    expect(tester.takeException(), isNull);
  });
}

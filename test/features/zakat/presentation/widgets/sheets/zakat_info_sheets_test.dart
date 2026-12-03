import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_breakdown_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_help_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_info_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_nisab_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_gold_price_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_silver_price_sheet.dart';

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

  ZakatReady readyState() => ZakatReady(
    entries: const ZakatEntriesEntity(cash: 1000, cropKg: 700),
    prices: prices(),
    result: const ZakatResultEntity(
      netWealth: 1000,
      nisabValue: 595000,
      wealthDue: 25,
      cropDueKg: 70,
      isCropPriceMissing: true,
      total: 25,
    ),
  );

  testWidgets('gold price sheet edits gold fields only', (tester) async {
    MetalPriceField? editedField;
    String? editedValue;

    await pumpZakatSheet(
      tester,
      ZakatGoldPriceSheet(
        prices: prices(),
        onUpdatePrice: (field, value) {
          editedField = field;
          editedValue = value;
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(3));

    await tester.enterText(find.byType(TextField).at(1), '7500');
    await tester.pump();
    expect(editedField, MetalPriceField.gold21);
    expect(editedValue, '7500');
  });

  testWidgets('silver price sheet edits silver field only', (tester) async {
    MetalPriceField? editedField;
    String? editedValue;

    await pumpZakatSheet(
      tester,
      ZakatSilverPriceSheet(
        prices: prices(),
        onUpdatePrice: (field, value) {
          editedField = field;
          editedValue = value;
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(1));

    await tester.enterText(find.byType(TextField).first, '120');
    await tester.pump();
    expect(editedField, MetalPriceField.silver);
    expect(editedValue, '120');
  });

  testWidgets('breakdown sheet shows entered rows and total', (tester) async {
    await pumpZakatWidget(
      tester,
      ZakatBreakdownSheet(state: readyState()),
    );

    expect(find.text(AppStrings.zakatBreakdownTitle), findsOneWidget);
    expect(find.text(AppStrings.zakatCash), findsOneWidget);
    expect(find.text(AppStrings.zakatBreakdownCropDue), findsOneWidget);
    expect(find.text(AppStrings.zakatBreakdownTotal), findsOneWidget);
  });

  testWidgets('info, help, and nisab sheets render content', (tester) async {
    await pumpZakatWidget(
      tester,
      const SingleChildScrollView(
        child: ZakatInfoSheet(topic: ZakatInfoTopic.cash),
      ),
    );
    expect(find.text(AppStrings.zakatInfoCashTitle), findsOneWidget);
    expect(find.text(AppStrings.zakatInfoCashBody), findsOneWidget);

    await pumpZakatWidget(
      tester,
      const SingleChildScrollView(child: ZakatHelpSheet()),
    );
    expect(find.text(AppStrings.zakatHelpTitle), findsOneWidget);
    expect(find.text(AppStrings.zakatHelpWealthTitle), findsOneWidget);

    await pumpZakatWidget(
      tester,
      SingleChildScrollView(child: ZakatNisabSheet(prices: prices())),
    );
    expect(find.text(AppStrings.zakatNisabSheetTitle), findsOneWidget);
    expect(find.textContaining('595,000'), findsOneWidget);
  });

  testWidgets('info sheets have no overflow at 320 and 1.5', (tester) async {
    await pumpZakatWidget(
      tester,
      const SingleChildScrollView(child: ZakatHelpSheet()),
      size: const Size(320, 640),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);
  });
}

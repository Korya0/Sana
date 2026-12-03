import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_amount_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_breakdown_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_crops_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_gold_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_help_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_info_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_nisab_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_gold_price_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_silver_price_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/sheets/zakat_silver_sheet.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_sheet_launcher.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_skeleton_view.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_actions.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_content.dart';

import '../../../../helpers/scroll_assertions.dart';
import '../widgets/zakat_widget_harness.dart';

void main() {
  group('Zakat responsive/scroll - route content', () {
    final viewports = <Size>[const Size(320, 640), const Size(400, 900)];
    final topInsets = <double>[0, 47];
    final themes = <String, ThemeData>{
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    };

    final states = <String, _TestCase>{
      'loading skeleton': const _TestCase.loading(),
      'failure': const _TestCase.failure(),
      'ready empty': _TestCase.ready(_readyEmpty()),
      'ready populated': _TestCase.ready(_readyPopulated()),
      'below nisab': _TestCase.ready(_readyBelowNisab()),
      'missing prices': _TestCase.ready(_readyMissingPrices()),
      'debts exceed wealth': _TestCase.ready(_readyDebtsExceedWealth()),
      'crop below nisab': _TestCase.ready(_readyCropBelowNisab()),
      'crop price missing': _TestCase.ready(_readyCropPriceMissing()),
    };

    for (final stateEntry in states.entries) {
      for (final viewport in viewports) {
        for (final topInset in topInsets) {
          for (final themeEntry in themes.entries) {
            testWidgets(
              '${stateEntry.key} no overflow ${viewport.width.toInt()}x${viewport.height.toInt()} '
              'inset=$topInset ${themeEntry.key} scale=1.5',
              (tester) async {
                await _pumpRouteState(
                  tester,
                  stateEntry.value,
                  size: viewport,
                  topInset: topInset,
                  textScale: 1.5,
                  theme: themeEntry.value,
                );

                expect(tester.takeException(), isNull);
                final positions = _scrollPositions(tester);
                final fits = positions.every((p) => p.maxScrollExtent <= 0.0);
                if (fits) {
                  expectNoExtraScroll(
                    tester,
                    reason:
                        '${stateEntry.key} should not scroll when it fits at $viewport inset=$topInset',
                  );
                }
              },
            );
          }
        }
      }
    }

    testWidgets('ready populated has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await _pumpRouteState(
        tester,
        _TestCase.ready(_readyPopulated()),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('long content case has positive scroll extent', (tester) async {
      await pumpZakatWidget(
        tester,
        CustomScrollView(
          slivers: [
            const CommonSliverAppBar(
              title: AppStrings.zakatTitle,
              isPinned: true,
              showBack: true,
            ),
            ZakatViewContent(
              state: _readyPopulated(),
              actions: ZakatViewActions.noop(),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 900)),
          ],
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
      final positions = find.byType(Scrollable).evaluate().map((e) {
        final widget = e.widget as Scrollable;
        return widget.controller?.position ??
            (e is StatefulElement && e.state is ScrollableState
                ? (e.state as ScrollableState).position
                : null);
      });
      expect(
        positions.any((p) => p != null && p.extentAfter > 0),
        isTrue,
        reason: 'legitimate long content must remain scrollable',
      );
    });
  });

  group('Zakat responsive - key sheets/dialogs', () {
    testWidgets('amount sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        ZakatAmountSheet(
          title: AppStrings.zakatCash,
          initialValue: '100000',
          onChanged: (_) {},
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('gold sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        SingleChildScrollView(
          child: ZakatGoldSheet(
            initialGrams: 100,
            initialKarat: GoldKarat.k21,
            initialIsJewelry: true,
            initialIncludeJewelry: true,
            prices: _prices(),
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

    testWidgets('silver sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        ZakatSilverSheet(
          initialGrams: 500,
          prices: _prices(),
          onGramsChanged: (_) {},
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('crops sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        SingleChildScrollView(
          child: ZakatCropsSheet(
            initialKg: 700,
            initialIrrigation: IrrigationType.rain,
            initialPricePerKg: 10,
            onKgChanged: (_) {},
            onIrrigationChanged: (_) {},
            onPricePerKgChanged: (_) {},
          ),
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('gold price sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        ZakatGoldPriceSheet(
          prices: _prices(),
          onUpdatePrice: (_, _) {},
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('silver price sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        ZakatSilverPriceSheet(
          prices: _prices(),
          onUpdatePrice: (_, _) {},
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('breakdown sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        ZakatBreakdownSheet(state: _readyPopulated()),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('info sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        const ZakatInfoSheet(topic: ZakatInfoTopic.gold),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('help sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        const ZakatHelpSheet(),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('nisab sheet has no overflow at 320x640 scale 1.5', (
      tester,
    ) async {
      await pumpZakatWidget(
        tester,
        ZakatNisabSheet(prices: _prices()),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sheet launcher opens key sheets without overflow at 320x640', (
      tester,
    ) async {
      final state = _readyPopulated();
      await pumpZakatWidget(
        tester,
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => ZakatSheetLauncher.openBreakdown(
              context,
              state: state,
            ),
            child: const Text('open'),
          ),
        ),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.zakatBreakdownTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

enum _TestKind { loading, failure, ready }

class _TestCase {
  const _TestCase.loading()
    : kind = _TestKind.loading,
      state = null,
      message = null;
  const _TestCase.failure()
    : kind = _TestKind.failure,
      state = null,
      message = 'تعذّر تحميل بيانات الزكاة';
  const _TestCase.ready(ZakatReady this.state)
    : kind = _TestKind.ready,
      message = null;

  final _TestKind kind;
  final ZakatReady? state;
  final String? message;
}

Future<void> _pumpRouteState(
  WidgetTester tester,
  _TestCase testCase, {
  required Size size,
  double topInset = 0,
  double textScale = 1,
  ThemeData? theme,
}) async {
  await pumpZakatWidget(
    tester,
    CustomScrollView(
      slivers: [
        const CommonSliverAppBar(
          title: AppStrings.zakatTitle,
          isPinned: true,
          showBack: true,
        ),
        _buildBody(testCase),
      ],
    ),
    size: size,
    textScale: textScale,
    theme: theme,
    viewPadding: EdgeInsets.only(top: topInset, bottom: 34),
  );

  if (testCase.kind == _TestKind.loading) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
}

Widget _buildBody(_TestCase testCase) {
  switch (testCase.kind) {
    case _TestKind.loading:
      return const ZakatSkeletonView();
    case _TestKind.failure:
      return SliverLayoutBuilder(
        builder: (context, constraints) => SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorView(
            message: testCase.message ?? 'خطأ',
            onRetry: () {},
            fillHeight: constraints.remainingPaintExtent,
            isEmbedded: true,
          ),
        ),
      );
    case _TestKind.ready:
      return ZakatViewContent(
        state: testCase.state!,
        actions: ZakatViewActions.noop(),
      );
  }
}

List<ScrollPosition> _scrollPositions(WidgetTester tester) {
  final positions = <ScrollPosition>[];
  for (final element in find.byType(Scrollable).evaluate()) {
    final widget = element.widget as Scrollable;
    final position =
        widget.controller?.position ??
        (element is StatefulElement && element.state is ScrollableState
            ? (element.state as ScrollableState).position
            : null);
    if (position != null) positions.add(position);
  }
  return positions;
}

MetalPricesEntity _prices() => MetalPricesEntity(
  gold24PerGram: 5000,
  gold21PerGram: 4375,
  gold18PerGram: 3750,
  silverPerGram: 60,
  updatedAt: DateTime(2026, 12, 1),
  source: MetalPriceSource.live,
);

ZakatReady _readyPopulated() => ZakatReady(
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
  prices: _prices(),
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

ZakatReady _readyEmpty() => const ZakatReady(
  entries: ZakatEntriesEntity(),
  result: ZakatResultEntity(isNisabMissing: true),
);

ZakatReady _readyBelowNisab() => ZakatReady(
  entries: const ZakatEntriesEntity(cash: 50000),
  prices: _prices(),
  result: const ZakatResultEntity(
    assets: 50000,
    netWealth: 50000,
    nisabValue: 371875,
    wealthDue: 1250,
    total: 1250,
    isBelowNisab: true,
  ),
);

ZakatReady _readyMissingPrices() => const ZakatReady(
  entries: ZakatEntriesEntity(cash: 100000),
  result: ZakatResultEntity(
    assets: 100000,
    netWealth: 100000,
    wealthDue: 2500,
    total: 2500,
    isNisabMissing: true,
  ),
);

ZakatReady _readyDebtsExceedWealth() => ZakatReady(
  entries: const ZakatEntriesEntity(cash: 1000, debtsIOwe: 5000),
  prices: _prices(),
  result: const ZakatResultEntity(
    assets: 1000,
    netWealth: 0,
    nisabValue: 371875,
    isDebtExceedsWealth: true,
  ),
);

ZakatReady _readyCropBelowNisab() => ZakatReady(
  entries: const ZakatEntriesEntity(cropKg: 500, cropPricePerKg: 10),
  prices: _prices(),
  result: const ZakatResultEntity(
    nisabValue: 371875,
    cropDueKg: 50,
    cropDueMoney: 500,
    total: 500,
    isCropBelowNisab: true,
  ),
);

ZakatReady _readyCropPriceMissing() => ZakatReady(
  entries: const ZakatEntriesEntity(cropKg: 700),
  prices: _prices(),
  result: const ZakatResultEntity(
    nisabValue: 371875,
    cropDueKg: 70,
    total: 0,
    isCropPriceMissing: true,
  ),
);

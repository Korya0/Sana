import 'package:flutter/material.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_actions.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_content.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ZakatSkeletonView extends StatelessWidget {
  const ZakatSkeletonView({super.key});

  static final ZakatReady _fakeState = ZakatReady(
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
      updatedAt: DateTime(2026),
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

  @override
  Widget build(BuildContext context) => Skeletonizer.sliver(
    child: SliverIgnorePointer(
      sliver: ZakatViewContent(
        state: _fakeState,
        actions: ZakatViewActions.noop(),
      ),
    ),
  );
}

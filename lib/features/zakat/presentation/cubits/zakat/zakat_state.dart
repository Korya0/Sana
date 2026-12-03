import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';

sealed class ZakatState {
  const ZakatState();
}

final class ZakatInitial extends ZakatState {
  const ZakatInitial();
}

final class ZakatLoading extends ZakatState {
  const ZakatLoading();
}

final class ZakatFailure extends ZakatState {
  const ZakatFailure(this.message);

  final String message;
}

final class ZakatReady extends ZakatState {
  const ZakatReady({
    required this.entries,
    required this.result,
    this.prices,
    this.isRefreshingPrices = false,
    this.priceFetchFailed = false,
    this.persistenceFailed = false,
  });

  final ZakatEntriesEntity entries;
  final MetalPricesEntity? prices;
  final ZakatResultEntity result;
  final bool isRefreshingPrices;
  final bool priceFetchFailed;
  final bool persistenceFailed;

  ZakatReady copyWith({
    ZakatEntriesEntity? entries,
    MetalPricesEntity? Function()? prices,
    ZakatResultEntity? result,
    bool? isRefreshingPrices,
    bool? priceFetchFailed,
    bool? persistenceFailed,
  }) => ZakatReady(
    entries: entries ?? this.entries,
    prices: prices != null ? prices() : this.prices,
    result: result ?? this.result,
    isRefreshingPrices: isRefreshingPrices ?? this.isRefreshingPrices,
    priceFetchFailed: priceFetchFailed ?? this.priceFetchFailed,
    persistenceFailed: persistenceFailed ?? this.persistenceFailed,
  );

  bool get hasEntries => !entries.isEmpty;
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/domain/use_cases/calculate_zakat_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/fetch_metal_prices_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/load_zakat_data_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/save_zakat_data_use_case.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';

class ZakatCubit extends Cubit<ZakatState> {
  ZakatCubit({
    required LoadZakatDataUseCase loadZakatData,
    required SaveZakatDataUseCase saveZakatData,
    required FetchMetalPricesUseCase fetchMetalPrices,
    required CalculateZakatUseCase calculateZakat,
    required AppLogger logger,
    ZakatAmountParser amountParser = const ZakatAmountParser(),
    DateTime Function() now = DateTime.now,
    Duration saveDebounce = AppConstants.zakatSaveDebounce400ms,
  }) : _loadZakatData = loadZakatData,
       _saveZakatData = saveZakatData,
       _fetchMetalPrices = fetchMetalPrices,
       _calculateZakat = calculateZakat,
       _logger = logger,
       _amountParser = amountParser,
       _now = now,
       _saveDebounce = saveDebounce,
       super(const ZakatInitial());

  final LoadZakatDataUseCase _loadZakatData;
  final SaveZakatDataUseCase _saveZakatData;
  final FetchMetalPricesUseCase _fetchMetalPrices;
  final CalculateZakatUseCase _calculateZakat;
  final AppLogger _logger;
  final ZakatAmountParser _amountParser;
  final DateTime Function() _now;
  final Duration _saveDebounce;

  Timer? _saveTimer;
  ZakatSavedDataEntity? _pendingSave;

  // Initializes cubit
  Future<void> initialize() async {
    if (isClosed) return;
    emit(const ZakatLoading());

    final result = await _loadZakatData();
    if (isClosed) return;

    switch (result) {
      case Success(data: final saved):
        final computed = _calculate(saved.entries, saved.prices);
        emit(
          ZakatReady(
            entries: saved.entries,
            prices: saved.prices,
            result: computed,
          ),
        );
        if (_shouldAutoRefresh(saved.prices)) {
          unawaited(refreshPrices(showLoading: false));
        }
      case FailureResult(:final failure):
        _logger.error('Zakat load failed', error: failure.message);
        emit(ZakatFailure(failure.message));
    }
  }

  // Refreshes prices
  Future<void> refreshPrices({bool showLoading = true}) async {
    if (kIsWeb) {
      final ready = _readyOrNull();
      if (ready != null && ready.isRefreshingPrices) {
        _emitReady(ready.copyWith(isRefreshingPrices: false));
      }
      return;
    }
    final current = state;
    if (current is ZakatReady && current.isRefreshingPrices) return;
    if (isClosed) return;

    final ready = _readyOrNull();
    if (ready != null) {
      _emitReady(
        ready.copyWith(isRefreshingPrices: true, priceFetchFailed: false),
      );
    } else if (showLoading) {
      // Keep current state usable; never emit ZakatLoading during refresh.
    }

    final result = await _fetchMetalPrices();
    if (isClosed) return;

    final latest = _readyOrNull();
    if (latest == null) return;

    switch (result) {
      case Success(data: final prices):
        final computed = _calculate(latest.entries, prices);
        final next = latest.copyWith(
          prices: () => prices,
          result: computed,
          isRefreshingPrices: false,
          priceFetchFailed: false,
        );
        emit(next);
        await _saveNow(next);
      case FailureResult(:final failure):
        _logger.error('Zakat price refresh failed', error: failure.message);
        final computed = _calculate(latest.entries, latest.prices);
        emit(
          latest.copyWith(
            result: computed,
            isRefreshingPrices: false,
            priceFetchFailed: true,
          ),
        );
    }
  }

  // Updates cash
  void updateCash(String raw) =>
      _updateEntries((e) => e.copyWith(cash: _parseOrNull(raw)));

  // Updates trade goods
  void updateTradeGoods(String raw) =>
      _updateEntries((e) => e.copyWith(tradeGoods: _parseOrNull(raw)));

  // Updates debts owed to me
  void updateDebtsOwedToMe(String raw) =>
      _updateEntries((e) => e.copyWith(debtsOwedToMe: _parseOrNull(raw)));

  // Updates debts I owe
  void updateDebtsIOwe(String raw) =>
      _updateEntries((e) => e.copyWith(debtsIOwe: _parseOrNull(raw)));

  // Updates gold grams
  void updateGoldGrams(String raw) =>
      _updateEntries((e) => e.copyWith(goldGrams: _parseOrNull(raw)));

  // Updates gold
  void updateGold(String raw) => updateGoldGrams(raw);

  // Updates gold karat
  void updateGoldKarat(GoldKarat karat) =>
      _updateEntries((e) => e.copyWith(goldKarat: karat));

  // Sets gold karat
  void setGoldKarat(GoldKarat karat) => updateGoldKarat(karat);

  // Sets gold jewelry
  void setGoldIsJewelry(bool value) =>
      _updateEntries((e) => e.copyWith(goldIsJewelry: value));

  // Sets include jewelry
  void setIncludeJewelry(bool value) =>
      _updateEntries((e) => e.copyWith(includeJewelry: value));

  // Updates silver grams
  void updateSilverGrams(String raw) =>
      _updateEntries((e) => e.copyWith(silverGrams: _parseOrNull(raw)));

  // Updates silver
  void updateSilver(String raw) => updateSilverGrams(raw);

  // Updates crop kg
  void updateCropKg(String raw) =>
      _updateEntries((e) => e.copyWith(cropKg: _parseOrNull(raw)));

  // Updates crop irrigation
  void updateCropIrrigation(IrrigationType type) =>
      _updateEntries((e) => e.copyWith(cropIrrigation: type));

  // Sets crop irrigation
  void setCropIrrigation(IrrigationType type) => updateCropIrrigation(type);

  // Updates crop price per kg
  void updateCropPricePerKg(String raw) =>
      _updateEntries((e) => e.copyWith(cropPricePerKg: _parseOrNull(raw)));

  // Sets nisab basis
  void setNisabBasis(NisabBasis basis) =>
      _updateEntries((e) => e.copyWith(nisabBasis: basis));

  // Updates metal price
  void updateMetalPrice(MetalPriceField field, String rawValue) {
    final ready = _readyOrNull();
    if (ready == null) return;
    final parsed = _amountParser.parse(rawValue);
    if (parsed == null) return;

    final base = ready.prices ?? _zeroManualPrices();
    final updated = _applyPriceField(base, field, parsed).copyWith(
      source: MetalPriceSource.manual,
      updatedAt: _now(),
    );
    final computed = _calculate(ready.entries, updated);
    final next = ready.copyWith(
      prices: () => updated,
      result: computed,
      priceFetchFailed: false,
    );
    if (isClosed) return;
    emit(next);
    _scheduleSave(next);
  }

  // Clears entries
  Future<void> clearEntries() async {
    final ready = _readyOrNull();
    if (ready == null) return;
    const entries = ZakatEntriesEntity();
    final computed = _calculate(entries, ready.prices);
    final next = ready.copyWith(entries: entries, result: computed);
    if (isClosed) return;
    emit(next);
    await _saveNow(next);
  }

  // Clears all
  Future<void> clearAll() => clearEntries();

  // Acknowledges persistence error
  void acknowledgePersistenceError() {
    final ready = _readyOrNull();
    if (ready == null || !ready.persistenceFailed) return;
    if (isClosed) return;
    emit(ready.copyWith(persistenceFailed: false));
  }

  // Acknowledges price fetch error
  void acknowledgePriceFetchError() {
    final ready = _readyOrNull();
    if (ready == null || !ready.priceFetchFailed) return;
    if (isClosed) return;
    emit(ready.copyWith(priceFetchFailed: false));
  }

  // Retries load
  Future<void> retry() => initialize();

  // Loads data
  Future<void> load() => initialize();

  @override
  Future<void> close() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final pending = _pendingSave;
    _pendingSave = null;
    if (pending != null) {
      await _saveZakatData(pending);
    }
    return super.close();
  }

  bool _shouldAutoRefresh(MetalPricesEntity? prices) {
    if (kIsWeb) return false;
    if (prices == null) return true;
    if (!prices.hasPositivePrices) return true;
    return prices.isOlderThan(AppConstants.zakatPriceMaxAge7d, _now());
  }

  ZakatReady? _readyOrNull() {
    final current = state;
    return current is ZakatReady ? current : null;
  }

  void _emitReady(ZakatReady ready) {
    if (isClosed) return;
    emit(ready);
  }

  ZakatResultEntity _calculate(
    ZakatEntriesEntity entries,
    MetalPricesEntity? prices,
  ) {
    return _calculateZakat(entries: entries, prices: prices);
  }

  double? _parseOrNull(String raw) => _amountParser.parse(raw);

  void _updateEntries(ZakatEntriesEntity Function(ZakatEntriesEntity) update) {
    final ready = _readyOrNull();
    if (ready == null) return;
    final nextEntries = update(ready.entries);
    if (nextEntries == ready.entries) return;
    final computed = _calculate(nextEntries, ready.prices);
    final next = ready.copyWith(entries: nextEntries, result: computed);
    if (isClosed) return;
    emit(next);
    _scheduleSave(next);
  }

  MetalPricesEntity _zeroManualPrices() => MetalPricesEntity(
    gold24PerGram: 0,
    gold21PerGram: 0,
    gold18PerGram: 0,
    silverPerGram: 0,
    updatedAt: _now(),
    source: MetalPriceSource.manual,
  );

  MetalPricesEntity _applyPriceField(
    MetalPricesEntity prices,
    MetalPriceField field,
    double value,
  ) {
    return switch (field) {
      MetalPriceField.gold24 => prices.copyWith(gold24PerGram: value),
      MetalPriceField.gold21 => prices.copyWith(gold21PerGram: value),
      MetalPriceField.gold18 => prices.copyWith(gold18PerGram: value),
      MetalPriceField.silver => prices.copyWith(silverPerGram: value),
    };
  }

  void _scheduleSave(ZakatReady ready) {
    _pendingSave = ZakatSavedDataEntity(
      entries: ready.entries,
      prices: ready.prices,
    );
    _saveTimer?.cancel();
    if (_saveDebounce == Duration.zero) {
      unawaited(_flushSave());
      return;
    }
    _saveTimer = Timer(_saveDebounce, () {
      unawaited(_flushSave());
    });
  }

  Future<void> _saveNow(ZakatReady ready) async {
    _saveTimer?.cancel();
    _saveTimer = null;
    _pendingSave = ZakatSavedDataEntity(
      entries: ready.entries,
      prices: ready.prices,
    );
    await _flushSave();
  }

  Future<void> _flushSave() async {
    final pending = _pendingSave;
    if (pending == null) return;
    _pendingSave = null;

    final result = await _saveZakatData(pending);
    if (isClosed) return;

    switch (result) {
      case Success<void>():
        return;
      case FailureResult<void>(:final failure):
        _logger.error('Zakat save failed', error: failure.message);
        final ready = _readyOrNull();
        if (ready == null) return;
        if (ready.persistenceFailed) return;
        emit(ready.copyWith(persistenceFailed: true));
    }
  }
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source_impl.dart';
import 'package:sana/features/zakat/data/models/metal_prices_model.dart';
import 'package:sana/features/zakat/data/models/zakat_entries_model.dart';
import 'package:sana/features/zakat/data/models/zakat_saved_data_model.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

void main() {
  late _FakeKeyValueStore store;
  late ZakatLocalDataSourceImpl dataSource;

  setUp(() {
    store = _FakeKeyValueStore();
    dataSource = ZakatLocalDataSourceImpl(store, const _SilentLogger());
  });

  ZakatSavedDataModel sample() => ZakatSavedDataModel(
    entries: const ZakatEntriesModel(cash: 100),
    prices: MetalPricesModel(
      gold24PerGram: 8000,
      gold21PerGram: 7000,
      gold18PerGram: 6000,
      silverPerGram: 100,
      updatedAt: DateTime(2026, 12, 1),
      source: MetalPriceSource.live,
    ),
  );

  test('empty store returns empty snapshot', () async {
    final result = await dataSource.read();

    expect(result.entries.cash, 0);
    expect(result.prices, isNull);
  });

  test('write then read returns identical data', () async {
    final model = sample();

    await dataSource.write(model);
    final result = await dataSource.read();

    expect(result.entries.cash, 100);
    expect(result.prices?.gold21PerGram, 7000);
    expect(result.prices?.source, MetalPriceSource.live);
  });

  test('corrupt JSON returns empty snapshot and backs up raw', () async {
    store.raw[AppStorageKeys.zakatState] = 'not json';

    final result = await dataSource.read();

    expect(result.entries.cash, 0);
    expect(store.raw[AppStorageKeys.zakatStateUnreadable], 'not json');
    expect(store.raw.containsKey(AppStorageKeys.zakatState), isFalse);
  });

  test('wrong version returns empty snapshot and backs up raw', () async {
    final raw = jsonEncode({
      ZakatConstants.versionKey: 999,
      ZakatConstants.entriesKey: {ZakatConstants.cashKey: 50},
    });
    store.raw[AppStorageKeys.zakatState] = raw;

    final result = await dataSource.read();

    expect(result.entries.cash, 0);
    expect(store.raw[AppStorageKeys.zakatStateUnreadable], raw);
    expect(store.raw.containsKey(AppStorageKeys.zakatState), isFalse);
  });

  test('non-map JSON returns empty snapshot and backs up raw', () async {
    store.raw[AppStorageKeys.zakatState] = jsonEncode([1, 2, 3]);

    final result = await dataSource.read();

    expect(result.entries.cash, 0);
    expect(
      store.raw[AppStorageKeys.zakatStateUnreadable],
      jsonEncode([1, 2, 3]),
    );
    expect(store.raw.containsKey(AppStorageKeys.zakatState), isFalse);
  });
}

class _FakeKeyValueStore implements AppKeyValueStore {
  final Map<String, dynamic> raw = {};

  @override
  T? read<T>(String key) => raw[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async {
    raw[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    raw.remove(key);
  }
}

class _SilentLogger extends AppLogger {
  const _SilentLogger();

  @override
  void warning(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

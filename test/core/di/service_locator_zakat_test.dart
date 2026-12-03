import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/di/features/zakat_di.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source.dart';
import 'package:sana/features/zakat/domain/repositories/metal_price_repository.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';
import 'package:sana/features/zakat/domain/use_cases/calculate_zakat_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/fetch_metal_prices_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/load_zakat_data_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/save_zakat_data_use_case.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_cubit.dart';

void main() {
  late GetIt container;

  setUp(() {
    container = GetIt.asNewInstance();
    container
      ..registerLazySingleton<AppLogger>(() => const AppLogger())
      ..registerLazySingleton<AppKeyValueStore>(() => _FakeKeyValueStore());
  });

  tearDown(() async {
    await container.reset();
  });

  test('registers zakat data sources and repositories', () {
    setupZakatDependencies(container);

    expect(container.isRegistered<ZakatLocalDataSource>(), isTrue);
    expect(container.isRegistered<MetalPriceRemoteDataSource>(), isTrue);
    expect(container.isRegistered<ZakatRepository>(), isTrue);
    expect(container.isRegistered<MetalPriceRepository>(), isTrue);
  });

  test('registers zakat use cases', () {
    setupZakatDependencies(container);

    expect(container.isRegistered<LoadZakatDataUseCase>(), isTrue);
    expect(container.isRegistered<SaveZakatDataUseCase>(), isTrue);
    expect(container.isRegistered<FetchMetalPricesUseCase>(), isTrue);
    expect(container.isRegistered<CalculateZakatUseCase>(), isTrue);
  });

  test('registers zakat cubit as factory and resolves dependencies', () async {
    setupZakatDependencies(container);

    expect(container.isRegistered<ZakatCubit>(), isTrue);

    final cubit = container<ZakatCubit>();
    addTearDown(cubit.close);

    expect(cubit, isA<ZakatCubit>());
  });

  test('resolves registered zakat dependencies', () {
    setupZakatDependencies(container);

    expect(container<ZakatLocalDataSource>(), isA<ZakatLocalDataSource>());
    expect(
      container<MetalPriceRemoteDataSource>(),
      isA<MetalPriceRemoteDataSource>(),
    );
    expect(container<ZakatRepository>(), isA<ZakatRepository>());
    expect(container<MetalPriceRepository>(), isA<MetalPriceRepository>());
    expect(container<LoadZakatDataUseCase>(), isA<LoadZakatDataUseCase>());
    expect(container<SaveZakatDataUseCase>(), isA<SaveZakatDataUseCase>());
    expect(
      container<FetchMetalPricesUseCase>(),
      isA<FetchMetalPricesUseCase>(),
    );
    expect(container<CalculateZakatUseCase>(), isA<CalculateZakatUseCase>());
  });
}

class _FakeKeyValueStore implements AppKeyValueStore {
  final Map<String, Object?> _data = <String, Object?>{};

  @override
  T? read<T>(String key) => _data[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }
}

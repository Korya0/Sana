import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source_impl.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source_impl.dart';
import 'package:sana/features/zakat/data/repositories/metal_price_repository_impl.dart';
import 'package:sana/features/zakat/data/repositories/zakat_repository_impl.dart';
import 'package:sana/features/zakat/domain/repositories/metal_price_repository.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';
import 'package:sana/features/zakat/domain/use_cases/calculate_zakat_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/fetch_metal_prices_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/load_zakat_data_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/save_zakat_data_use_case.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_cubit.dart';

void setupZakatDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ZakatLocalDataSource>(
      () => ZakatLocalDataSourceImpl(sl(), sl()),
    )
    // Zakat - dedicated Dio for metal price API (avoid global Dio type conflict)
    ..registerLazySingleton<MetalPriceRemoteDataSource>(
      () => MetalPriceRemoteDataSourceImpl(
        Dio(
          BaseOptions(
            baseUrl: ZakatConstants.goldBrokerBaseUrl,
            connectTimeout: ZakatConstants.requestTimeout6s,
            receiveTimeout: ZakatConstants.requestTimeout6s,
            headers: const {'Accept': 'application/json'},
          ),
        ),
        sl(),
      ),
    )
    ..registerLazySingleton<ZakatRepository>(
      () => ZakatRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<MetalPriceRepository>(
      () => MetalPriceRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => LoadZakatDataUseCase(sl()))
    ..registerLazySingleton(() => SaveZakatDataUseCase(sl()))
    ..registerLazySingleton(() => FetchMetalPricesUseCase(sl()))
    ..registerLazySingleton(() => const CalculateZakatUseCase())
    ..registerFactory(
      () => ZakatCubit(
        loadZakatData: sl(),
        saveZakatData: sl(),
        fetchMetalPrices: sl(),
        calculateZakat: sl(),
        logger: sl<AppLogger>(),
      ),
    );
}

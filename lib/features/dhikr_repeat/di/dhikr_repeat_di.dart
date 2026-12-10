import 'package:get_it/get_it.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source_impl.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source_impl.dart';
import 'package:sana/features/dhikr_repeat/data/repositories/dhikr_repeat_repository_impl.dart';
import 'package:sana/features/dhikr_repeat/domain/repositories/dhikr_repeat_repository.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_notification_navigation.dart';

void setupDhikrRepeatDependencies(GetIt sl) {
  DhikrRepeatNotificationNavigation.register();

  sl
    // Data sources
    ..registerLazySingleton<DhikrRepeatLocalDataSource>(
      () => DhikrRepeatLocalDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<DhikrRepeatSchedulerDataSource>(
      DhikrRepeatSchedulerDataSourceImpl.new,
    )
    // Repository
    ..registerLazySingleton<DhikrRepeatRepository>(
      () => DhikrRepeatRepositoryImpl(sl(), sl(), sl()),
    )
    // Cubit
    ..registerFactory<DhikrRepeatCubit>(
      () => DhikrRepeatCubit(repository: sl(), notificationService: sl()),
    );
}

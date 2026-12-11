import 'package:get_it/get_it.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source_impl.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source_impl.dart';
import 'package:sana/features/salawat_repeat/data/repositories/salawat_repeat_repository_impl.dart';
import 'package:sana/features/salawat_repeat/domain/repositories/salawat_repeat_repository.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_notification_navigation.dart';

void setupSalawatRepeatDependencies(GetIt sl) {
  sl<NotificationNavigation>().register(
    SalawatRepeatConstants.owner,
    SalawatRepeatNotificationNavigation.open,
  );

  sl
    // Data sources
    ..registerLazySingleton<SalawatRepeatLocalDataSource>(
      () => SalawatRepeatLocalDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<SalawatRepeatSchedulerDataSource>(
      SalawatRepeatSchedulerDataSourceImpl.new,
    )
    // Repository
    ..registerLazySingleton<SalawatRepeatRepository>(
      () => SalawatRepeatRepositoryImpl(sl(), sl(), sl()),
    )
    // Cubit
    ..registerFactory<SalawatRepeatCubit>(
      () => SalawatRepeatCubit(repository: sl(), notificationService: sl()),
    );
}

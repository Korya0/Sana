import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/di/features/salawat_repeat_di.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source.dart';
import 'package:sana/features/salawat_repeat/domain/repositories/salawat_repeat_repository.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';

void main() {
  late GetIt container;

  group('SalawatRepeatDi', () {
    setUp(() {
      container = GetIt.asNewInstance()
        ..registerLazySingleton<NotificationNavigation>(
          () => NotificationNavigation(),
        );
    });

    tearDown(() async {
      await container.reset();
    });

    test('registers data sources and repository', () {
      setupSalawatRepeatDependencies(container);

      expect(container.isRegistered<SalawatRepeatLocalDataSource>(), isTrue);
      expect(
        container.isRegistered<SalawatRepeatSchedulerDataSource>(),
        isTrue,
      );
      expect(container.isRegistered<SalawatRepeatRepository>(), isTrue);
    });

    test('registers the cubit as a factory', () {
      setupSalawatRepeatDependencies(container);

      expect(container.isRegistered<SalawatRepeatCubit>(), isTrue);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/di/features/azkar_di.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_local_data_source.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source.dart';
import 'package:sana/features/azkar/data/data_sources/custom_category_local_data_source.dart';
import 'package:sana/features/azkar/data/data_sources/tasbeeh_local_data_source.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_cleaner.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_repository.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_tasbeeh_settings_repository.dart';
import 'package:sana/features/azkar/domain/repositories/custom_category_repository.dart';
import 'package:sana/features/azkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/azkar/domain/use_cases/delete_custom_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/delete_tasbeeh_item_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_custom_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_tasbeeh_items_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_zikrs_by_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/save_custom_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/save_tasbeeh_item_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/update_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';

void main() {
  late GetIt container;

  group('AzkarDi', () {
    setUp(() {
      container = GetIt.asNewInstance()
        ..registerLazySingleton<NotificationNavigation>(
          () => NotificationNavigation(),
        );
    });

    tearDown(() async {
      await container.reset();
    });

    test('registers data sources and repositories', () {
      setupAzkarDependencies(container);

      expect(container.isRegistered<AzkarLocalDataSource>(), isTrue);
      expect(container.isRegistered<CustomCategoryLocalDataSource>(), isTrue);
      expect(container.isRegistered<TasbeehLocalDataSource>(), isTrue);
      expect(container.isRegistered<AzkarReminderLocalDataSource>(), isTrue);
      expect(container.isRegistered<AzkarRepository>(), isTrue);
      expect(container.isRegistered<CustomCategoryRepository>(), isTrue);
      expect(
        container.isRegistered<AzkarTasbeehSettingsRepository>(),
        isTrue,
      );
      expect(container.isRegistered<TasbeehRepository>(), isTrue);
      expect(container.isRegistered<AzkarReminderRepository>(), isTrue);
      expect(container.isRegistered<AzkarReminderCleaner>(), isTrue);
    });

    test('registers every use case', () {
      setupAzkarDependencies(container);

      expect(container.isRegistered<GetAzkarCategoriesUseCase>(), isTrue);
      expect(container.isRegistered<GetCustomCategoriesUseCase>(), isTrue);
      expect(container.isRegistered<SaveCustomCategoryUseCase>(), isTrue);
      expect(container.isRegistered<DeleteCustomCategoryUseCase>(), isTrue);
      expect(container.isRegistered<GetZikrsByCategoryUseCase>(), isTrue);
      expect(
        container.isRegistered<GetAzkarTasbeehSettingsUseCase>(),
        isTrue,
      );
      expect(
        container.isRegistered<UpdateAzkarTasbeehSettingsUseCase>(),
        isTrue,
      );
      expect(container.isRegistered<GetTasbeehItemsUseCase>(), isTrue);
      expect(container.isRegistered<SaveTasbeehItemUseCase>(), isTrue);
      expect(container.isRegistered<DeleteTasbeehItemUseCase>(), isTrue);
    });

    test('registers every cubit', () {
      setupAzkarDependencies(container);

      expect(container.isRegistered<AzkarCategoriesCubit>(), isTrue);
      expect(container.isRegistered<CustomAzkarCubit>(), isTrue);
      expect(container.isRegistered<AzkarCubit>(), isTrue);
      expect(container.isRegistered<AzkarTasbeehSettingsCubit>(), isTrue);
      expect(container.isRegistered<AzkarRemindersCubit>(), isTrue);
      expect(container.isRegistered<TasbeehCubit>(), isTrue);
    });
  });
}

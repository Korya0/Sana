import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_repository.dart';
import 'package:sana/features/azkar/domain/repositories/custom_category_repository.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_tasbeeh_settings_repository.dart';
import 'package:sana/features/azkar/domain/use_cases/get_zikrs_by_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_custom_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/update_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_grid.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_section.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_skeleton.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_category_actions_bottom_sheet.dart';

import '../../../../helpers/scroll_assertions.dart';

void main() {
  group('AzkarSection', () {
    setUp(() {
      sl.registerLazySingleton<AzkarRemindersCubit>(
        () => AzkarRemindersCubit(
          repository: _StubReminderRepository(),
          notificationService: NotificationService(
            platform: _StubNotificationPlatform(),
            store: _StubNotificationStore(),
            logger: const AppLogger(),
          ),
        ),
      );
    });

    tearDown(() async => sl.reset());
    testWidgets('shows the skeleton before the first load', (tester) async {
      await _pump(tester, _cubit(categories: const []));

      expect(find.byType(AzkarCategoriesSkeleton), findsOneWidget);
    });

    testWidgets('renders a cell per category inside the grid', (tester) async {
      final cubit = _cubit(
        categories: const [
          AzkarCategoryEntity(
            key: 'morning',
            title: 'أذكار الصباح',
            cardTitle: 'الصباح',
          ),
          AzkarCategoryEntity(
            key: 'evening',
            title: 'أذكار المساء',
            cardTitle: 'المساء',
          ),
        ],
      );
      await cubit.loadCategories();

      await _pump(tester, cubit);

      expect(find.byType(AzkarCategoriesGrid), findsOneWidget);
      expect(find.text('الصباح'), findsOneWidget);
      expect(find.text('المساء'), findsOneWidget);
    });

    testWidgets('shows the section title without a duplicate manage entry', (
      tester,
    ) async {
      final cubit = _cubit(categories: const []);
      await cubit.loadCategories();
      await _pump(tester, cubit);

      expect(find.text(AppStrings.azkarHeader), findsOneWidget);
      expect(find.text(AppStrings.manageCustomAzkar), findsNothing);
    });

    testWidgets('offers a create action in the empty state', (tester) async {
      final cubit = _cubit(categories: const []);
      await cubit.loadCategories();

      await _pump(tester, cubit);

      expect(find.text(AppStrings.azkarCategoriesEmptyTitle), findsOneWidget);
      expect(find.text(AppStrings.azkarCategoriesEmptyMessage), findsOneWidget);
      expect(find.text(AppStrings.addCustomAzkar), findsOneWidget);
      expectNoExtraScroll(
        tester,
        reason: 'home empty section must not scroll',
      );
    });

    testWidgets(
      'renders the error inside an inline card with retry and create actions',
      (tester) async {
        final repository = _FakeAzkarRepository(
          categories: const [],
          failure: true,
        );
        final cubit = AzkarCategoriesCubit(
          GetAzkarCategoriesUseCase(repository),
          GetCustomCategoriesUseCase(_FakeCustomCategoryRepository()),
          GetZikrsByCategoryUseCase(_FakeAzkarRepository(categories: const [])),
        );
        await cubit.loadCategories();

        await _pump(tester, cubit);

        expect(find.byType(AppSectionCard), findsOneWidget);
        expect(find.byType(AppStateView), findsOneWidget);
        expect(find.text(AppStrings.azkarLoadError), findsOneWidget);
        expect(find.text(AppStrings.tryAgain), findsOneWidget);
        expect(find.text(AppStrings.addCustomAzkar), findsOneWidget);
        expect(find.byType(AppButton), findsOneWidget);
        expect(find.byType(AppTextButton), findsOneWidget);
        expect(find.byIcon(AppIcons.error), findsOneWidget);
        expect(find.text(AppStrings.manageCustomAzkar), findsNothing);
        expectNoExtraScroll(
          tester,
          reason: 'home error section must not scroll',
        );
      },
    );

    testWidgets('shows the error message and retries', (tester) async {
      final repository = _FakeAzkarRepository(
        categories: const [],
        failure: true,
      );
      final cubit = AzkarCategoriesCubit(
        GetAzkarCategoriesUseCase(repository),
        GetCustomCategoriesUseCase(_FakeCustomCategoryRepository()),
        GetZikrsByCategoryUseCase(_FakeAzkarRepository(categories: const [])),
      );
      await cubit.loadCategories();

      await _pump(tester, cubit);
      expect(find.text(AppStrings.azkarLoadError), findsOneWidget);

      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(repository.categoryCalls, 2);
    });

    testWidgets(
      'shows an error strip above the grid when loaded partially',
      (tester) async {
        final repository = _FakeAzkarRepository(
          categories: const [],
          failure: true,
        );
        final cubit = AzkarCategoriesCubit(
          GetAzkarCategoriesUseCase(repository),
          GetCustomCategoriesUseCase(
            _FakeCustomCategoryRepository(
              customCategories: const [
                CustomCategoryEntity(id: 'custom_1', name: 'قسمي', azkar: []),
              ],
            ),
          ),
          GetZikrsByCategoryUseCase(_FakeAzkarRepository(categories: const [])),
        );
        await cubit.loadCategories();

        await _pump(tester, cubit);

        expect(find.byType(AppStateStrip), findsOneWidget);
        expect(find.text('تعذّر التحميل'), findsOneWidget);
        expect(find.byType(AzkarCategoriesGrid), findsOneWidget);
        expect(find.text('قسمي'), findsOneWidget);
      },
    );

    testWidgets('long press opens the category actions sheet', (tester) async {
      final cubit = _cubit(
        categories: const [
          AzkarCategoryEntity(
            key: 'morning',
            title: 'أذكار الصباح',
            cardTitle: 'الصباح',
          ),
        ],
      );
      await cubit.loadCategories();
      await _pump(tester, cubit);

      await tester.longPress(find.text('الصباح').first);
      // The overflow marquee animates forever; settle a fixed window instead.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AzkarCategoryActionsBottomSheet), findsOneWidget);
    });
  });
}

Future<void> _pump(WidgetTester tester, AzkarCategoriesCubit cubit) async {
  addTearDown(cubit.close);
  final azkarTasbeehSettingsCubit = _azkarTasbeehSettingsCubit();
  await azkarTasbeehSettingsCubit.loadSettings();
  addTearDown(azkarTasbeehSettingsCubit.close);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: azkarTasbeehSettingsCubit),
        ],
        child: const Scaffold(
          body: CustomScrollView(slivers: [AzkarSection()]),
        ),
      ),
    ),
  );
}

AzkarTasbeehSettingsCubit _azkarTasbeehSettingsCubit() {
  final repository = _FakeAzkarTasbeehSettingsRepository();
  return AzkarTasbeehSettingsCubit(
    GetAzkarTasbeehSettingsUseCase(repository),
    UpdateAzkarTasbeehSettingsUseCase(repository),
  );
}

class _FakeAzkarTasbeehSettingsRepository
    implements AzkarTasbeehSettingsRepository {
  @override
  Future<Result<AzkarTasbeehSettingsEntity>> getAzkarTasbeehSettings() async =>
      Result.success(AzkarTasbeehSettingsEntity(fontSize: 20));

  @override
  Future<Result<void>> updateAzkarTasbeehSettings(
    AzkarTasbeehSettingsEntity settings,
  ) async => const Result.success(null);
}

AzkarCategoriesCubit _cubit({required List<AzkarCategoryEntity> categories}) =>
    AzkarCategoriesCubit(
      GetAzkarCategoriesUseCase(_FakeAzkarRepository(categories: categories)),
      GetCustomCategoriesUseCase(_FakeCustomCategoryRepository()),
      GetZikrsByCategoryUseCase(_FakeAzkarRepository(categories: const [])),
    );

class _FakeAzkarRepository implements AzkarRepository {
  _FakeAzkarRepository({required this.categories, this.failure = false});

  final List<AzkarCategoryEntity> categories;
  final bool failure;
  int categoryCalls = 0;

  @override
  Future<Result<List<AzkarCategoryEntity>>> getCategories() async {
    categoryCalls++;
    if (failure) {
      return const Result.failure(CacheFailure(message: 'تعذّر التحميل'));
    }
    return Result.success(categories);
  }

  @override
  Future<Result<List<ZikrEntity>>> getZikrsByCategory(
    String categoryKey,
  ) async => const Result.success([]);
}

class _FakeCustomCategoryRepository implements CustomCategoryRepository {
  _FakeCustomCategoryRepository({this.customCategories = const []});

  final List<CustomCategoryEntity> customCategories;

  @override
  Future<Result<void>> deleteCustomCategory(String id) async =>
      const Result.success(null);

  @override
  Future<Result<CustomCategoryEntity?>> getCustomCategoryById(
    String id,
  ) async => const Result.success(null);

  @override
  Future<Result<List<CustomCategoryEntity>>> getCustomCategories() async =>
      Result.success(customCategories);

  @override
  Future<Result<void>> saveCustomCategory(
    CustomCategoryEntity category,
  ) async => const Result.success(null);
}

class _StubReminderRepository implements AzkarReminderRepository {
  @override
  Result<List<AzkarReminderEntity>> load() => const Success([]);

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async =>
      const Success(null);

  @override
  Future<Result<void>> delete(String notificationId) async =>
      const Success(null);

  @override
  Future<Result<void>> deleteByCategory(String categoryId) async =>
      const Success(null);
}

class _StubNotificationPlatform implements NotificationPlatform {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactNotifications() async => true;

  @override
  Future<void> requestExactAlarmsPermission() async {}

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> cancel(String id) async {}

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {}
}

class _StubNotificationStore implements NotificationStore {
  @override
  List<AppNotification> load() => const [];

  @override
  Future<void> save(List<AppNotification> notifications) async {}
}

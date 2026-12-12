import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_repository.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_tasbeeh_settings_repository.dart';
import 'package:sana/features/azkar/domain/repositories/custom_category_repository.dart';
import 'package:sana/features/azkar/domain/use_cases/delete_custom_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_zikrs_by_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/update_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/common/zikr_counter.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_list_content.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_list_skeleton.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  group('ZikrListContent', () {
    testWidgets('shows the skeleton before the first load', (tester) async {
      await _pump(tester, _cubit(azkar: const []));

      expect(find.byType(ZikrListSkeleton), findsOneWidget);
    });

    testWidgets('shows the empty message for an empty category', (
      tester,
    ) async {
      final cubit = _cubit(azkar: const []);
      await cubit.loadAzkar('morning', categoryTitle: 'أذكار الصباح');

      await _pump(tester, cubit);

      expect(find.text(AppStrings.azkarEmpty), findsOneWidget);
    });

    testWidgets('shows the error message and retries', (tester) async {
      final cubit = _cubit(azkar: const [], failure: true);
      await cubit.loadAzkar('morning', categoryTitle: 'أذكار الصباح');
      var retries = 0;

      await _pump(tester, cubit, onRetry: () => retries++);

      expect(find.text('تعذّر التحميل'), findsOneWidget);

      final retryButton = find.widgetWithText(
        AppButton,
        AppStrings.tryAgain,
      );
      await tester.ensureVisible(retryButton);
      await tester.tap(retryButton);
      await tester.pump(const Duration(milliseconds: 150));

      expect(retries, 1);
    });

    testWidgets('shows one focused zikr and navigates between azkar', (
      tester,
    ) async {
      final cubit = _cubit(
        azkar: const [
          ZikrEntity(id: 1, text: 'سبحان الله', count: 33),
          ZikrEntity(id: 2, text: 'الحمد لله', count: 33),
        ],
      );
      await cubit.loadAzkar('morning', categoryTitle: 'أذكار الصباح');

      await _pump(tester, cubit);

      expect(find.byType(ZikrItemCard), findsOneWidget);
      expect(find.text('سبحان الله'), findsOneWidget);
      expect(find.text('الحمد لله'), findsNothing);
      expect(find.text('قرأت 0 من 2'), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      expect(find.byType(ZikrItemCard), findsOneWidget);
      expect(find.text('سبحان الله'), findsNothing);
      expect(find.text('الحمد لله'), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text('سبحان الله'), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text('الحمد لله'), findsOneWidget);

      await tester.tap(find.text(AppStrings.previous));
      await tester.pumpAndSettle();

      expect(find.text('سبحان الله'), findsOneWidget);
    });

    testWidgets('completing a zikr automatically focuses the next incomplete', (
      tester,
    ) async {
      final cubit = _cubit(
        azkar: const [
          ZikrEntity(id: 1, text: 'سبحان الله', count: 1),
          ZikrEntity(id: 2, text: 'الحمد لله', count: 1),
        ],
      );
      await cubit.loadAzkar('morning', categoryTitle: 'أذكار الصباح');
      await _pump(tester, cubit);

      await tester.tap(find.byType(ZikrCounter));
      await tester.pumpAndSettle();

      expect(find.text('سبحان الله'), findsNothing);
      expect(find.text('الحمد لله'), findsOneWidget);
      expect(find.text('قرأت 1 من 2'), findsOneWidget);
    });

    testWidgets('copies the category, zikr, and virtue as formatted text', (
      tester,
    ) async {
      String? clipboardText;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            final arguments = call.arguments as Map<Object?, Object?>;
            clipboardText = arguments['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final cubit = _cubit(
        azkar: const [
          ZikrEntity(
            id: 1,
            text: 'اللهم بارك لهما',
            count: 1,
            description: 'فضل الذكر',
          ),
        ],
      );
      await cubit.loadAzkar('marriage', categoryTitle: 'أذكار الزواج');
      await _pump(tester, cubit);

      await tester.tap(find.byIcon(AppIcons.copy));
      await tester.pumpAndSettle();

      expect(
        clipboardText,
        '«أذكار الزواج»\n\n'
        '«اللهم بارك لهما»\n\n'
        '«فضل الذكر: فضل الذكر»',
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  });
}

Future<void> _pump(
  WidgetTester tester,
  AzkarCubit cubit, {
  VoidCallback? onRetry,
}) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, child) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: child!);
    },
    home: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: _settingsCubit()),
      ],
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            ZikrListContent(
              categoryKey: 'test-category',
              onRetry: onRetry ?? () {},
            ),
          ],
        ),
      ),
    ),
  ),
);

AzkarCubit _cubit({required List<ZikrEntity> azkar, bool failure = false}) {
  final customRepository = _FakeCustomCategoryRepository();
  final azkarRepository = _FakeAzkarRepository(
    azkar: azkar,
    failure: failure,
  );

  return AzkarCubit(
    GetZikrsByCategoryUseCase(azkarRepository),
    GetAzkarCategoriesUseCase(azkarRepository),
    DeleteCustomCategoryUseCase(customRepository),
    customRepository,
  );
}

AzkarTasbeehSettingsCubit _settingsCubit() {
  final repository = _FakeAzkarTasbeehSettingsRepository();

  return AzkarTasbeehSettingsCubit(
    GetAzkarTasbeehSettingsUseCase(repository),
    UpdateAzkarTasbeehSettingsUseCase(repository),
  );
}

class _FakeAzkarRepository implements AzkarRepository {
  _FakeAzkarRepository({required this.azkar, this.failure = false});

  final List<ZikrEntity> azkar;
  final bool failure;

  @override
  Future<Result<List<AzkarCategoryEntity>>> getCategories() async =>
      const Result.success([
        AzkarCategoryEntity(
          key: 'morning',
          title: 'أذكار الصباح',
          cardTitle: 'الصباح',
        ),
      ]);

  @override
  Future<Result<List<ZikrEntity>>> getZikrsByCategory(
    String categoryKey,
  ) async {
    if (failure) {
      return const Result.failure(CacheFailure(message: 'تعذّر التحميل'));
    }
    return Result.success(azkar);
  }
}

class _FakeCustomCategoryRepository implements CustomCategoryRepository {
  @override
  Future<Result<void>> deleteCustomCategory(String id) async =>
      const Result.success(null);

  @override
  Future<Result<CustomCategoryEntity?>> getCustomCategoryById(
    String id,
  ) async => const Result.success(null);

  @override
  Future<Result<List<CustomCategoryEntity>>> getCustomCategories() async =>
      const Result.success([]);

  @override
  Future<Result<void>> saveCustomCategory(
    CustomCategoryEntity category,
  ) async => const Result.success(null);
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

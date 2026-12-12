import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_tasbeeh_settings_repository.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/update_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/views/zikr_form_view.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_home_options_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_category_actions_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_settings_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/edit_target_count_bottom_sheet.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  group('rapid taps', () {
    testWidgets(
      'the add-zikr page saves once and returns to the previous page',
      (tester) async {
        final saved = <ZikrEntity>[];

        await _openSheetFromSecondPage(
          tester,
          (context) => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => ZikrFormView(
                args: ZikrFormViewArgs(
                  generateNextId: () => 1700000000000000,
                  onSave: saved.add,
                ),
              ),
            ),
          ),
        );

        final fields = find.descendant(
          of: find.byType(ZikrFormView),
          matching: find.byType(TextField),
        );
        await tester.enterText(fields.at(0), 'سبحان الله');
        await tester.enterText(fields.at(2), '33');

        final save = find.descendant(
          of: find.byType(ZikrFormView),
          matching: find.widgetWithText(AppTextButton, AppStrings.save),
        );
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.tap(save);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();

        expect(saved, hasLength(1));
        expect(find.text(_secondPageLabel), findsOneWidget);
      },
    );

    testWidgets('a home option sheet keeps the page below it', (tester) async {
      AzkarHomeOption? captured;
      final cubit = _buildAzkarTasbeehSettingsCubit();
      await cubit.loadSettings();
      addTearDown(cubit.close);

      await _openSheetFromSecondPage(tester, (context) async {
        captured = await AppBottomSheet.show<AzkarHomeOption>(
          context: context,
          child: AzkarHomeOptionsBottomSheet(
            azkarTasbeehSettingsCubit: cubit,
          ),
        );
      });

      final tile = find.text(AppStrings.manageCustomAzkar);
      await tester.tap(tile);
      await tester.tap(tile);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(captured, AzkarHomeOption.manageCustomAzkar);
      expect(find.text(_secondPageLabel), findsOneWidget);
    });

    testWidgets('a category action sheet keeps the page below it', (
      tester,
    ) async {
      AzkarCategoryAction? captured;

      await _openSheetFromSecondPage(tester, (context) async {
        captured = await AppBottomSheet.show<AzkarCategoryAction>(
          context: context,
          child: const AzkarCategoryActionsBottomSheet(
            isCustom: true,
            canRestore: true,
          ),
        );
      });

      final tile = find.text(AppStrings.editZikr);
      await tester.tap(tile);
      await tester.tap(tile);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(captured, AzkarCategoryAction.edit);
      expect(find.text(_secondPageLabel), findsOneWidget);
    });

    testWidgets('the target count sheet keeps the page below it', (
      tester,
    ) async {
      await _openSheetFromSecondPage(
        tester,
        (context) => AppBottomSheet.show<int>(
          context: context,
          enableDrag: false,
          child: const EditTargetCountBottomSheet(initialCount: 33),
        ),
      );

      final save = find.widgetWithText(AppTextButton, AppStrings.save);
      await tester.tap(save);
      await tester.tap(save);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text(_secondPageLabel), findsOneWidget);
    });

    testWidgets('the font size back button keeps the page below it', (
      tester,
    ) async {
      final repository = _FakeAzkarTasbeehSettingsRepository();
      final cubit = AzkarTasbeehSettingsCubit(
        GetAzkarTasbeehSettingsUseCase(repository),
        UpdateAzkarTasbeehSettingsUseCase(repository),
      );
      await cubit.loadSettings();
      addTearDown(cubit.close);

      await _openSheetFromSecondPage(
        tester,
        (context) => AppBottomSheet.show<bool>(
          context: context,
          child: BlocProvider<AzkarTasbeehSettingsCubit>.value(
            value: cubit,
            child: const ReadingSettingsBottomSheet(isNested: true),
          ),
        ),
      );

      final back = find.byIcon(AppIcons.back);
      await tester.tap(back);
      await tester.tap(back);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text(_secondPageLabel), findsOneWidget);
    });
  });
}

const _secondPageLabel = 'second page';

Future<void> _openSheetFromSecondPage(
  WidgetTester tester,
  Future<void> Function(BuildContext context) openSheet,
) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: Center(
                      child: Builder(
                        builder: (context) => TextButton(
                          onPressed: () => openSheet(context),
                          child: const Text(_secondPageLabel),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('push'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('push'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(_secondPageLabel));
  await tester.pumpAndSettle();
}

AzkarTasbeehSettingsCubit _buildAzkarTasbeehSettingsCubit() {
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

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/features/azkar_tasbeeh_router.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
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
import 'package:sana/features/azkar/domain/use_cases/get_custom_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_zikrs_by_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/save_custom_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/update_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/views/custom_azkar_form_view.dart';
import 'package:sana/features/azkar/presentation/views/zikr_form_view.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_text_content.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/custom_azkar_form_items_section.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/edit_target_count_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/custom_azkar_form/zikr_form_item_tile.dart';
import 'package:toastification/toastification.dart';

import '../../../../helpers/locale_app_harness.dart';
import '../../../../helpers/scroll_assertions.dart';

late _FakeCustomCategoryRepository _customRepository;
late _FakeAzkarRepository _azkarRepository;

void main() {
  group('CustomAzkarFormView', () {
    setUp(() {
      _customRepository = _FakeCustomCategoryRepository();
      _azkarRepository = _FakeAzkarRepository();
      sl.registerFactory<CustomAzkarCubit>(
        () => _buildCubit(_customRepository, _azkarRepository),
      );
      sl.registerFactory<AzkarTasbeehSettingsCubit>(
        _buildAzkarTasbeehSettingsCubit,
      );
      sl.registerFactory<GetCustomCategoriesUseCase>(
        () => GetCustomCategoriesUseCase(_customRepository),
      );
      sl.registerFactory<GetAzkarCategoriesUseCase>(
        () => GetAzkarCategoriesUseCase(_azkarRepository),
      );
      sl.registerFactory<GetZikrsByCategoryUseCase>(
        () => GetZikrsByCategoryUseCase(_azkarRepository),
      );
    });

    tearDown(() async {
      await sl.reset();
    });

    testWidgets(
      'save stays disabled until a name and at least one zikr exist',
      (tester) async {
        await _pumpForm(tester, const CustomAzkarFormView());

        // Initially the name is empty and there are no azkar.
        expect(_saveButton(tester).onPressed, isNull);

        // A name alone is not enough.
        await tester.enterText(find.byType(TextField).first, 'قسمي');
        await tester.pump();
        expect(_saveButton(tester).onPressed, isNull);

        // Add a zikr through the floating button.
        await tester.tap(find.byIcon(AppIcons.addCircle));
        await tester.pumpAndSettle();

        final formFields = find.descendant(
          of: find.byType(ZikrFormView),
          matching: find.byType(TextField),
        );
        expect(formFields, findsNWidgets(3));

        await tester.enterText(formFields.at(0), 'سبحان الله');
        await tester.enterText(formFields.at(2), '33');
        await _tapZikrFormSave(tester);

        // Name + one zikr enables save.
        expect(_saveButton(tester).onPressed, isNotNull);
      },
    );

    testWidgets('meets the accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpForm(tester, const CustomAzkarFormView());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      semantics.dispose();
    });

    testWidgets('info icon opens custom azkar help dialog', (tester) async {
      await _pumpForm(tester, const CustomAzkarFormView());

      await tester.tap(find.byTooltip(AppStrings.helpGuide));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text(AppStrings.azkarHelpStepCustomAzkarForm),
        findsOneWidget,
      );
    });

    testWidgets(
      'save stays disabled in edit mode until a value changes',
      (tester) async {
        const category = CustomCategoryEntity(
          id: 'custom_1',
          name: 'قسمي',
          azkar: [
            ZikrEntity(id: 1, text: 'سبحان الله', count: 33, isUserAdded: true),
          ],
        );

        await _pumpForm(
          tester,
          const CustomAzkarFormView(initialCategory: category),
        );

        // Nothing changed yet.
        expect(_saveButton(tester).onPressed, isNull);

        // Changing the name enables save.
        await tester.enterText(find.byType(TextField).first, 'قسمي جديد');
        await tester.pump();
        expect(_saveButton(tester).onPressed, isNotNull);

        // Reverting the change disables save again.
        await tester.enterText(find.byType(TextField).first, 'قسمي');
        await tester.pump();
        expect(_saveButton(tester).onPressed, isNull);
      },
    );

    testWidgets('the zikr preview uses the saved font size', (tester) async {
      const category = CustomCategoryEntity(
        id: 'custom_1',
        name: 'قسمي',
        azkar: [
          ZikrEntity(id: 1, text: 'سبحان الله', count: 33, isUserAdded: true),
        ],
      );

      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
      );
      await tester.pumpAndSettle();

      final content = tester.widget<ReadingTextContent>(
        find.byType(ReadingTextContent),
      );
      expect(content.fontSize, 26);
    });

    testWidgets('names from custom and built-in categories are treated as '
        'duplicates', (tester) async {
      _customRepository.categories = const [
        CustomCategoryEntity(
          id: 'custom_other',
          name: 'أذكار الصباح',
          azkar: [],
        ),
      ];
      _azkarRepository.categories = const [
        AzkarCategoryEntity(
          key: 'builtin',
          title: 'أذكار المساء',
          cardTitle: 'أذكار المساء',
        ),
      ];

      await _pumpForm(tester, const CustomAzkarFormView());
      await _addZikr(tester);

      for (final duplicate in ['أذكار المساء', 'أذكار الصباح']) {
        await tester.enterText(_nameField(tester), duplicate);
        await tester.pump();
        await tester.tap(_saveFinder(tester));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.categoryNameDuplicate), findsOneWidget);
      }
      expect(_customRepository.saves, isEmpty);
    });

    testWidgets(
      'editing an existing zikr replaces it and marks the form dirty',
      (
        tester,
      ) async {
        const category = CustomCategoryEntity(
          id: 'custom_1',
          name: 'قسمي',
          azkar: [
            ZikrEntity(id: 1, text: 'سبحان الله', count: 33, isUserAdded: true),
          ],
        );
        await _pumpForm(
          tester,
          const CustomAzkarFormView(initialCategory: category),
        );
        expect(_saveButton(tester).onPressed, isNull);

        await _openTileAction(tester, 0, AppStrings.editZikr);
        expect(find.byType(ZikrFormView), findsOneWidget);

        final formFields = find.descendant(
          of: find.byType(ZikrFormView),
          matching: find.byType(TextField),
        );
        await tester.enterText(formFields.at(0), 'الحمد لله');
        await _tapZikrFormSave(tester);

        expect(find.text('الحمد لله'), findsOneWidget);
        expect(find.text('سبحان الله'), findsNothing);
        expect(_saveButton(tester).onPressed, isNotNull);
      },
    );

    testWidgets('a built-in category locks its name and only edits the target '
        'count of its original zikrs', (tester) async {
      const category = CustomCategoryEntity(
        id: 'builtin_1',
        name: 'قسمي',
        azkar: [ZikrEntity(id: 1, text: 'سبحان الله', count: 33)],
      );
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
      );

      expect(find.byIcon(AppIcons.lock), findsOneWidget);
      expect(tester.widget<TextField>(_nameField(tester)).readOnly, isTrue);

      // Saving the same count leaves the form untouched.
      await _openTileAction(tester, 0, AppStrings.editZikr);
      expect(find.byType(EditTargetCountBottomSheet), findsOneWidget);
      await _tapSheetSave(tester, find.byType(EditTargetCountBottomSheet));
      expect(_saveButton(tester).onPressed, isNull);

      // A new count is written back to the zikr.
      await _openTileAction(tester, 0, AppStrings.editZikr);
      final countField = find.descendant(
        of: find.byType(EditTargetCountBottomSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(countField, '15');
      await _tapSheetSave(tester, find.byType(EditTargetCountBottomSheet));

      expect(_saveButton(tester).onPressed, isNotNull);
      final item = tester
          .widget<CustomAzkarFormItemsSection>(
            find.byType(CustomAzkarFormItemsSection),
          )
          .items
          .single;
      expect(item.count, 15);
    });

    testWidgets('deleting a built-in user-added zikr asks for confirmation', (
      tester,
    ) async {
      const category = CustomCategoryEntity(
        id: 'builtin_1',
        name: 'قسمي',
        azkar: [
          ZikrEntity(id: 1, text: 'مضاف', count: 1, isUserAdded: true),
        ],
      );
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
      );

      // Cancelling keeps the item.
      await _openTileAction(tester, 0, AppStrings.deleteZikr);
      await tester.tap(find.text(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(find.text('مضاف'), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNull);

      // Confirming removes it.
      await _openTileAction(tester, 0, AppStrings.deleteZikr);
      await tester.tap(find.text(AppStrings.delete));
      await tester.pumpAndSettle();
      expect(find.text('مضاف'), findsNothing);
      expect(_saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('a locked built-in zikr cannot be deleted', (tester) async {
      const category = CustomCategoryEntity(
        id: 'builtin_1',
        name: 'قسمي',
        azkar: [ZikrEntity(id: 1, text: 'أصلي', count: 3)],
      );
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
      );

      await tester.tap(_tileInfo(tester, 0));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.deleteZikr), findsNothing);

      // Even when the items-section delete callback is invoked directly the
      // view must refuse to remove a locked built-in zikr.
      final section = tester.widget<CustomAzkarFormItemsSection>(
        find.byType(CustomAzkarFormItemsSection),
      );
      section.onDelete(0);
      await tester.pumpAndSettle();

      expect(find.text('أصلي'), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNull);
    });

    testWidgets('reordering zikrs changes their order and enables save', (
      tester,
    ) async {
      const category = CustomCategoryEntity(
        id: 'custom_1',
        name: 'قسمي',
        azkar: [
          ZikrEntity(id: 1, text: 'الأول', count: 3, isUserAdded: true),
          ZikrEntity(id: 2, text: 'الثاني', count: 3, isUserAdded: true),
          ZikrEntity(id: 3, text: 'الثالث', count: 3, isUserAdded: true),
        ],
      );
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
      );

      final start = tester.getCenter(find.text('الأول'));
      final end = tester.getCenter(find.text('الثالث'));
      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      await gesture.moveTo(end);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      final items = tester
          .widget<CustomAzkarFormItemsSection>(
            find.byType(CustomAzkarFormItemsSection),
          )
          .items;
      expect(
        items.map((zikr) => zikr.text).toList(),
        isNot(['الأول', 'الثاني', 'الثالث']),
      );
      expect(_saveButton(tester).onPressed, isNotNull);
    });

    testWidgets(
      'a failed save shows an error toast and keeps the form usable',
      (
        tester,
      ) async {
        const failureMessage = 'تعذّر الحفظ التجريبي';
        _customRepository
          ..failSave = true
          ..failureMessage = failureMessage;
        var didPop = false;

        await _pumpForm(
          tester,
          const CustomAzkarFormView(),
          onPopped: (_) => didPop = true,
        );
        await tester.enterText(_nameField(tester), 'قسمي');
        await _addZikr(tester);

        await tester.tap(_saveFinder(tester));
        await tester.pumpAndSettle();

        expect(find.text(failureMessage), findsOneWidget);
        expect(_saveButton(tester).onPressed, isNotNull);
        expect(didPop, isFalse);
        expect(_customRepository.saves, isEmpty);

        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets('saving an unchanged edit pops without saving', (tester) async {
      const category = CustomCategoryEntity(
        id: 'custom_1',
        name: 'قسمي',
        azkar: [
          ZikrEntity(id: 1, text: 'سبحان الله', count: 33, isUserAdded: true),
        ],
      );
      var didPop = false;
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
        onPopped: (_) => didPop = true,
      );

      // Capture the enabled save action while the form is dirty.
      await tester.enterText(_nameField(tester), 'قسمي جديد');
      await tester.pump();
      final enabledSave = _saveButton(tester).onPressed!;

      // Revert the name, then invoke the still-live callback: the form must
      // short-circuit because it is no longer dirty.
      await tester.enterText(_nameField(tester), 'قسمي');
      await tester.pump();
      enabledSave();
      await tester.pumpAndSettle();

      expect(didPop, isTrue);
      expect(_customRepository.saves, isEmpty);
    });

    testWidgets('the back button pops a clean form immediately', (
      tester,
    ) async {
      const category = CustomCategoryEntity(
        id: 'custom_1',
        name: 'قسمي',
        azkar: [
          ZikrEntity(id: 1, text: 'سبحان الله', count: 33, isUserAdded: true),
        ],
      );
      var didPop = false;
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
        onPopped: (_) => didPop = true,
      );

      await tester.tap(find.byTooltip(AppStrings.back));
      await tester.pumpAndSettle();

      expect(didPop, isTrue);
      expect(find.byType(CustomAzkarFormView), findsNothing);
    });

    testWidgets('the back button and system pop guard unsaved changes', (
      tester,
    ) async {
      const category = CustomCategoryEntity(
        id: 'custom_1',
        name: 'قسمي',
        azkar: [
          ZikrEntity(id: 1, text: 'سبحان الله', count: 33, isUserAdded: true),
        ],
      );
      var didPop = false;
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategory: category),
        onPopped: (_) => didPop = true,
      );

      await tester.enterText(_nameField(tester), 'قسمي جديد');
      await tester.tap(find.byTooltip(AppStrings.back));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.unsavedChangesDialogTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.unsavedChangesCancel));
      await tester.pumpAndSettle();
      expect(didPop, isFalse);
      expect(find.byType(CustomAzkarFormView), findsOneWidget);

      // PopScope routes system back through the same guard.
      final formContext = tester.element(find.byType(CustomAzkarFormView));
      Navigator.of(formContext).maybePop();
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.unsavedChangesDialogTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.unsavedChangesConfirm));
      await tester.pumpAndSettle();
      expect(didPop, isTrue);
    });

    testWidgets('form header row fits a scaled small screen', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          builder: (context, child) {
            AppSize.init(context);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.5),
                ),
                child: child!,
              ),
            );
          },
          home: const CustomAzkarFormView(),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'does not scroll at 1.5 text scale in every supported viewport',
      (tester) async {
        for (final viewport in _viewports) {
          await _pumpForm(
            tester,
            const CustomAzkarFormView(),
            size: viewport.size,
            topInset: viewport.topInset,
            textScale: 1.5,
          );
          expectNoExtraScroll(
            tester,
            reason:
                'custom azkar form must not scroll at ${viewport.size} '
                'with top inset ${viewport.topInset}',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );

    testWidgets('scrolls when the zikr list is taller than the viewport', (
      tester,
    ) async {
      final category = CustomCategoryEntity(
        id: 'custom_1',
        name: 'قسمي',
        azkar: [
          for (var index = 0; index < 12; index++)
            ZikrEntity(
              id: index,
              text: 'سبحان الله',
              count: 33,
              isUserAdded: true,
            ),
        ],
      );
      await _pumpForm(
        tester,
        CustomAzkarFormView(initialCategory: category),
        size: const Size(320, 640),
      );

      final outer = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(outer.position.extentAfter, greaterThan(0));
    });

    testWidgets('loads a custom category by id', (tester) async {
      _customRepository.categories = const [
        CustomCategoryEntity(
          id: 'custom_9',
          name: 'قسم محمّل',
          azkar: [
            ZikrEntity(id: 3, text: 'ذكر محمّل', count: 7, isUserAdded: true),
          ],
        ),
      ];

      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategoryId: 'custom_9'),
      );

      expect(
        tester.widget<TextField>(_nameField(tester)).controller?.text,
        'قسم محمّل',
      );
      expect(find.text('ذكر محمّل'), findsOneWidget);
      // Loaded but unchanged, so save stays disabled.
      expect(_saveButton(tester).onPressed, isNull);

      await tester.enterText(_nameField(tester), 'قسم معدّل');
      await tester.pump();
      expect(_saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('loads a built-in category by id and locks its name', (
      tester,
    ) async {
      _azkarRepository
        ..categories = const [
          AzkarCategoryEntity(
            key: 'morning',
            title: 'أذكار الصباح',
            cardTitle: 'أذكار الصباح',
          ),
        ]
        ..zikrs = const {
          'morning': [ZikrEntity(id: 1, text: 'سبحان الله', count: 33)],
        };

      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategoryId: 'morning'),
      );

      expect(
        tester.widget<TextField>(_nameField(tester)).controller?.text,
        'أذكار الصباح',
      );
      expect(find.text('سبحان الله'), findsOneWidget);
      expect(find.byIcon(AppIcons.lock), findsOneWidget);
      expect(tester.widget<TextField>(_nameField(tester)).readOnly, isTrue);
      expect(_saveButton(tester).onPressed, isNull);
    });

    testWidgets('shows an error state for an unknown category id', (
      tester,
    ) async {
      await _pumpForm(
        tester,
        const CustomAzkarFormView(initialCategoryId: 'custom_missing'),
      );

      expect(find.text(AppStrings.pageNotFound), findsOneWidget);
      expect(find.byTooltip(AppStrings.back), findsOneWidget);
    });
  });
}

const _viewports = <({Size size, double topInset})>[
  (size: Size(320, 640), topInset: 0),
  (size: Size(320, 640), topInset: 47),
  (size: Size(400, 900), topInset: 0),
  (size: Size(400, 900), topInset: 47),
];

Future<void> _pumpForm(
  WidgetTester tester,
  Widget form, {
  void Function(Object?)? onPopped,
  Size size = const Size(800, 1200),
  double topInset = 0,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: topInset);
  addTearDown(tester.view.reset);

  final formWidget = form as CustomAzkarFormView;
  final initialCategory = formWidget.initialCategory;
  final initialCategoryId = formWidget.initialCategoryId ?? initialCategory?.id;
  // The real form route now loads by id, so seed the fakes it loads from.
  if (initialCategory != null) {
    if (initialCategory.id.startsWith('custom_')) {
      _customRepository.categories = [initialCategory];
    } else {
      _azkarRepository.categories = [
        AzkarCategoryEntity(
          key: initialCategory.id,
          title: initialCategory.name,
          cardTitle: initialCategory.name,
        ),
      ];
      _azkarRepository.zikrs = {initialCategory.id: initialCategory.azkar};
    }
  }
  final router = GoRouter(
    initialLocation: '/test',
    routes: [
      GoRoute(
        path: '/test',
        builder: (context, state) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                final result = await context.pushNamed<Object?>(
                  AppRoutes.customAzkarFormView,
                  queryParameters: initialCategoryId == null
                      ? const {}
                      : {
                          AppRoutes.customAzkarFormCategoryIdParam:
                              initialCategoryId,
                        },
                );
                onPopped?.call(result);
              },
              child: const Text('open form'),
            ),
          ),
        ),
      ),
      ...azkarTasbeehRoutes,
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ToastificationWrapper(
      child: localeAppRouter(
        theme: AppTheme.light,
        routerConfig: router,
        builder: (context, child) {
          AppSize.init(context);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          );
        },
      ),
    ),
  );

  await tester.tap(find.text('open form'));
  await tester.pumpAndSettle();
}

Finder _nameField(WidgetTester tester) => find.byType(TextField).first;

Finder _tileInfo(WidgetTester tester, int index) => find
    .descendant(
      of: find.byType(ZikrFormItemTile),
      matching: find.byIcon(AppIcons.info),
    )
    .at(index);

Future<void> _openTileAction(
  WidgetTester tester,
  int index,
  String label,
) async {
  await tester.tap(_tileInfo(tester, index));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _tapSheetSave(WidgetTester tester, Finder sheet) async {
  final save = find.descendant(
    of: sheet,
    matching: find.widgetWithText(AppTextButton, AppStrings.save),
  );
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

Future<void> _tapZikrFormSave(WidgetTester tester) async {
  final save = find.descendant(
    of: find.byType(ZikrFormView),
    matching: find.widgetWithText(AppTextButton, AppStrings.save),
  );
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

Future<void> _addZikr(
  WidgetTester tester, {
  String text = 'سبحان الله',
  String count = '33',
}) async {
  await tester.tap(find.byIcon(AppIcons.addCircle));
  await tester.pumpAndSettle();

  final formFields = find.descendant(
    of: find.byType(ZikrFormView),
    matching: find.byType(TextField),
  );
  await tester.enterText(formFields.at(0), text);
  await tester.enterText(formFields.at(2), count);
  await _tapZikrFormSave(tester);
}

Finder _saveFinder(WidgetTester tester) =>
    find.widgetWithText(AppTextButton, AppStrings.save);

AppTextButton _saveButton(WidgetTester tester) =>
    tester.widget<AppTextButton>(_saveFinder(tester));

CustomAzkarCubit _buildCubit(
  _FakeCustomCategoryRepository customRepository,
  _FakeAzkarRepository azkarRepository,
) {
  return CustomAzkarCubit(
    getCustomCategoriesUseCase: GetCustomCategoriesUseCase(customRepository),
    saveCustomCategoryUseCase: SaveCustomCategoryUseCase(customRepository),
    deleteCustomCategoryUseCase: DeleteCustomCategoryUseCase(customRepository),
    getAzkarCategoriesUseCase: GetAzkarCategoriesUseCase(azkarRepository),
  );
}

AzkarTasbeehSettingsCubit _buildAzkarTasbeehSettingsCubit() {
  final repository = _FakeAzkarTasbeehSettingsRepository();
  return AzkarTasbeehSettingsCubit(
    GetAzkarTasbeehSettingsUseCase(repository),
    UpdateAzkarTasbeehSettingsUseCase(repository),
  );
}

class _FakeAzkarRepository implements AzkarRepository {
  List<AzkarCategoryEntity> categories = const [];
  Map<String, List<ZikrEntity>> zikrs = const {};

  @override
  Future<Result<List<AzkarCategoryEntity>>> getCategories() async =>
      Result.success(categories);

  @override
  Future<Result<List<ZikrEntity>>> getZikrsByCategory(
    String categoryKey,
  ) async => Result.success(zikrs[categoryKey] ?? const []);
}

class _FakeAzkarTasbeehSettingsRepository
    implements AzkarTasbeehSettingsRepository {
  @override
  Future<Result<AzkarTasbeehSettingsEntity>> getAzkarTasbeehSettings() async =>
      Result.success(AzkarTasbeehSettingsEntity(fontSize: 26));

  @override
  Future<Result<void>> updateAzkarTasbeehSettings(
    AzkarTasbeehSettingsEntity settings,
  ) async => const Result.success(null);
}

class _FakeCustomCategoryRepository implements CustomCategoryRepository {
  List<CustomCategoryEntity> categories = [];
  final List<CustomCategoryEntity> saves = [];
  bool failSave = false;
  String failureMessage = 'تعذّر الحفظ';

  @override
  Future<Result<void>> deleteCustomCategory(String id) async {
    categories = categories.where((c) => c.id != id).toList();
    return const Result.success(null);
  }

  @override
  Future<Result<CustomCategoryEntity?>> getCustomCategoryById(String id) async {
    for (final category in categories) {
      if (category.id == id) return Result.success(category);
    }
    return const Result.success(null);
  }

  @override
  Future<Result<List<CustomCategoryEntity>>> getCustomCategories() async =>
      Result.success(categories);

  @override
  Future<Result<void>> saveCustomCategory(
    CustomCategoryEntity category,
  ) async {
    if (failSave) {
      return Result.failure(CacheFailure(message: failureMessage));
    }
    saves.add(category);
    categories = [
      ...categories.where((c) => c.id != category.id),
      category,
    ];
    return const Result.success(null);
  }
}

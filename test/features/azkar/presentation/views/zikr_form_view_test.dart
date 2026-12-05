import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/presentation/views/zikr_form_view.dart';

void main() {
  testWidgets('saves normalized zikr text with an optional virtue', (
    tester,
  ) async {
    ZikrEntity? saved;
    await _pumpView(tester, onSave: (zikr) => saved = zikr);

    final fields = _fields(tester);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), '  سبحان   الله  ');
    await tester.enterText(fields.at(1), 'فضل عظيم');
    await tester.enterText(fields.at(2), '33');
    await _tapSave(tester);

    expect(saved, isNotNull);
    expect(saved!.text, 'سبحان الله');
    expect(saved!.description, 'فضل عظيم');
    expect(saved!.count, 33);
    expect(saved!.isUserAdded, isTrue);
  });

  testWidgets('saves without a virtue as a null description', (tester) async {
    ZikrEntity? saved;
    await _pumpView(tester, onSave: (zikr) => saved = zikr);

    final fields = _fields(tester);
    await tester.enterText(fields.at(0), 'الحمد لله');
    await tester.enterText(fields.at(2), '10');
    await _tapSave(tester);

    expect(saved?.description, isNull);
  });

  testWidgets('editing pre-fills fields and preserves the zikr identity', (
    tester,
  ) async {
    ZikrEntity? saved;
    const initial = ZikrEntity(
      id: 7,
      text: 'الله أكبر',
      count: 5,
      description: 'فضل قديم',
      isUserAdded: true,
    );
    await _pumpView(
      tester,
      initialZikr: initial,
      onSave: (zikr) => saved = zikr,
    );

    final fields = _fields(tester);
    expect(tester.widget<TextField>(fields.at(1)).controller?.text, 'فضل قديم');
    await tester.enterText(fields.at(1), 'فضل جديد');
    await _tapSave(tester);

    expect(saved?.id, initial.id);
    expect(saved?.description, 'فضل جديد');
    expect(saved?.count, initial.count);
    expect(saved?.isUserAdded, initial.isUserAdded);
  });

  testWidgets('save stays disabled while optional virtue is too short', (
    tester,
  ) async {
    await _pumpView(tester, onSave: (_) {});

    final fields = _fields(tester);
    await tester.enterText(fields.at(0), 'سبحان الله');
    await tester.enterText(fields.at(2), '33');
    await tester.enterText(fields.at(1), 'ف');
    await tester.pump();
    expect(_saveButton(tester).onPressed, isNull);

    await tester.enterText(fields.at(1), 'فضل حسن');
    await tester.pump();
    expect(_saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('text and virtue respect their character limits', (tester) async {
    await _pumpView(tester, onSave: (_) {});

    final fields = _fields(tester);
    await tester.enterText(fields.at(0), 'سَ' * 600);
    await tester.enterText(fields.at(1), 'سَ' * 300);
    await tester.pump();

    expect(
      tester.widget<TextField>(fields.at(0)).controller!.text.characters.length,
      AppConstants.zikrTextMaxLength,
    );
    expect(
      tester.widget<TextField>(fields.at(1)).controller!.text.characters.length,
      AppConstants.zikrVirtueMaxLength,
    );
  });

  testWidgets('target count accepts at most four digits', (tester) async {
    ZikrEntity? saved;
    await _pumpView(tester, onSave: (zikr) => saved = zikr);

    final fields = _fields(tester);
    await tester.enterText(fields.at(0), 'سبحان الله');
    await tester.enterText(fields.at(2), '12345');
    await tester.pump();

    expect(tester.widget<TextField>(fields.at(2)).controller?.text, '1234');
    await _tapSave(tester);
    expect(saved?.count, 1234);
  });

  testWidgets('back asks before discarding unsaved changes', (tester) async {
    await _pumpView(tester, onSave: (_) {});

    await tester.enterText(_fields(tester).at(0), 'سبحان الله');
    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.unsavedChangesDialogTitle), findsOneWidget);
  });

  testWidgets('back closes an unchanged form immediately', (tester) async {
    await _pumpView(
      tester,
      initialZikr: const ZikrEntity(id: 1, text: 'سبحان الله', count: 33),
      onSave: (_) {},
    );

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();

    expect(find.byType(ZikrFormView), findsNothing);
  });
}

Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) {
    AppSize.init(context);
    return Directionality(textDirection: TextDirection.rtl, child: child!);
  },
  home: Scaffold(body: home),
);

Future<void> _pumpView(
  WidgetTester tester, {
  required ValueChanged<ZikrEntity> onSave,
  ZikrEntity? initialZikr,
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final view = ZikrFormView(
    args: ZikrFormViewArgs(
      initialZikr: initialZikr,
      generateNextId: () => 1700000000000000,
      onSave: onSave,
    ),
  );
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => view),
            ),
            child: const Text('open form'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open form'));
  await tester.pumpAndSettle();
}

Finder _fields(WidgetTester tester) => find.descendant(
  of: find.byType(ZikrFormView),
  matching: find.byType(TextField),
);

AppTextButton _saveButton(WidgetTester tester) => tester.widget<AppTextButton>(
  find.descendant(
    of: find.byType(ZikrFormView),
    matching: find.widgetWithText(AppTextButton, AppStrings.save),
  ),
);

Future<void> _tapSave(WidgetTester tester) async {
  final save = find.descendant(
    of: find.byType(ZikrFormView),
    matching: find.widgetWithText(AppTextButton, AppStrings.save),
  );
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

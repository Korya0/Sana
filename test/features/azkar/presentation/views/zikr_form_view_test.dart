import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/features/azkar/data/constants/azkar_constants.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/presentation/views/zikr_form_view.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  group('ZikrFormView', () {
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

    testWidgets('meets the accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpView(tester, onSave: (_) {});

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      semantics.dispose();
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
      expect(
        tester.widget<TextField>(fields.at(1)).controller?.text,
        'فضل قديم',
      );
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

    testWidgets('text and virtue respect their character limits', (
      tester,
    ) async {
      await _pumpView(tester, onSave: (_) {});

      final fields = _fields(tester);
      await tester.enterText(fields.at(0), 'سَ' * 600);
      await tester.enterText(fields.at(1), 'سَ' * 300);
      await tester.pump();

      expect(
        tester
            .widget<TextField>(fields.at(0))
            .controller!
            .text
            .characters
            .length,
        zikrTextMaxLength,
      );
      expect(
        tester
            .widget<TextField>(fields.at(1))
            .controller!
            .text
            .characters
            .length,
        zikrVirtueMaxLength,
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

    testWidgets(
      'does not scroll at 1.5 text scale in every supported viewport',
      (tester) async {
        for (final viewport in _viewports) {
          await _pumpView(
            tester,
            onSave: (_) {},
            size: viewport.size,
            topInset: viewport.topInset,
            textScale: 1.5,
          );
          // The shared helper also inspects the text fields' internal
          // scrollables, whose empty cursor line is a fraction taller than the
          // field at 1.5x, so only the outer scroll view is asserted here.
          final outer = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          expect(
            outer.position.extentAfter,
            0,
            reason:
                'zikr form must not scroll at ${viewport.size} '
                'with top inset ${viewport.topInset}',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );

    testWidgets('scrolls when the form is taller than the viewport', (
      tester,
    ) async {
      await _pumpView(
        tester,
        onSave: (_) {},
        size: const Size(320, 400),
        textScale: 1.5,
      );

      final outer = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(outer.position.extentAfter, greaterThan(0));
    });
  });
}

const _viewports = <({Size size, double topInset})>[
  (size: Size(320, 640), topInset: 0),
  (size: Size(320, 640), topInset: 47),
  (size: Size(400, 900), topInset: 0),
  (size: Size(400, 900), topInset: 47),
];

Widget _app(Widget home, {double textScale = 1}) => localeApp(
  theme: AppTheme.light,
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
  home: Scaffold(body: home),
);

Future<void> _pumpView(
  WidgetTester tester, {
  required ValueChanged<ZikrEntity> onSave,
  ZikrEntity? initialZikr,
  Size size = const Size(400, 900),
  double topInset = 0,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: topInset);
  addTearDown(tester.view.reset);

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
      textScale: textScale,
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

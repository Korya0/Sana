import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_form_sheet.dart';

import '../../../helpers/locale_app_harness.dart';

Future<void> _pumpFormSheetOpener(
  WidgetTester tester, {
  required VoidCallback onSubmit,
  required VoidCallback onClose,
}) async {
  final formKey = GlobalKey<FormState>();
  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              unawaited(
                AppBottomSheet.show<void>(
                  context: context,
                  child: Builder(
                    builder: (sheetContext) => AppFormSheet(
                      formKey: formKey,
                      title: 'form title',
                      fields: const [Text('field one')],
                      onSubmit: onSubmit,
                      onClose: () async {
                        onClose();
                        sheetContext.popOnce();
                      },
                    ),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('AppFormSheet', () {
    testWidgets('save action fires onSubmit', (tester) async {
      var submitted = false;
      await _pumpFormSheetOpener(
        tester,
        onSubmit: () => submitted = true,
        onClose: () {},
      );

      expect(find.byType(AppFormSheet), findsOneWidget);
      expect(find.text('field one'), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pump(const Duration(milliseconds: 200));
      expect(submitted, isTrue);
    });

    testWidgets('close affordance calls onClose and pops the sheet', (
      tester,
    ) async {
      var closed = false;
      await _pumpFormSheetOpener(
        tester,
        onSubmit: () {},
        onClose: () => closed = true,
      );

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(find.byType(AppFormSheet), findsNothing);
    });
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/overlays/app_dialog.dart';
import 'package:sana/core/widgets/overlays/app_sheet_header.dart';

import '../../../helpers/locale_app_harness.dart';

Future<void> _pumpDialogOpener(
  WidgetTester tester, {
  required WidgetBuilder builder,
  required void Function(Object? result) onResult,
}) async {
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
          builder: (context) {
            Future<void> open() async {
              final result = await AppDialog.show<Object>(
                context: context,
                builder: builder,
              );
              onResult(result);
            }

            return TextButton(
              onPressed: () => unawaited(open()),
              child: const Text('open'),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('AppDialog', () {
    testWidgets('close affordance pops with a null result', (tester) async {
      Object? result = 'unset';
      var completed = false;
      await _pumpDialogOpener(
        tester,
        builder: (dialogContext) => Padding(
          padding: EdgeInsets.all(AppSize.p16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(
                title: 'dialog title',
                onDismiss: () => dialogContext.popOnce(),
              ),
              const Text('dialog body'),
            ],
          ),
        ),
        onResult: (value) {
          result = value;
          completed = true;
        },
      );

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('dialog body'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      expect(completed, isTrue);
      expect(result, isNull);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('returns the value popped by the content', (tester) async {
      Object? result;
      await _pumpDialogOpener(
        tester,
        builder: (dialogContext) => TextButton(
          onPressed: () => dialogContext.popOnce<String>('done'),
          child: const Text('finish'),
        ),
        onResult: (value) => result = value,
      );

      await tester.tap(find.text('finish'));
      await tester.pumpAndSettle();

      expect(result, 'done');
      expect(find.byType(Dialog), findsNothing);
    });
  });
}

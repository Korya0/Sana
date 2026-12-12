import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:toastification/toastification.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppToast', () {
    Future<void> pumpToast(
      WidgetTester tester,
      void Function(BuildContext context) show,
    ) async {
      await tester.pumpWidget(
        ToastificationWrapper(
          child: localeApp(
            theme: AppTheme.light,
            builder: (context, child) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: true),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              );
            },
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => show(context),
                    child: const Text('show'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> clearToast(WidgetTester tester) async {
      // Let autoCloseDuration elapse so no pending timers remain.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    // Post-tap settling uses 16 ms steps so the fake clock stays well
    // inside the 2 s autoClose window while the toast is asserted.
    testWidgets('renders AppInsetCard with side bar and message', (
      tester,
    ) async {
      await pumpToast(
        tester,
        (context) => AppToast.show(
          context,
          'تم النسخ بنجاح',
          type: AppToastType.success,
        ),
      );

      await tester.tap(find.text('show'));
      await tester.pumpAndSettle(const Duration(milliseconds: 16));

      expect(find.byType(AppInsetCard), findsOneWidget);
      expect(find.text('تم النسخ بنجاح'), findsOneWidget);
      await clearToast(tester);
    });

    testWidgets('same message twice within the window shows one toast', (
      tester,
    ) async {
      await pumpToast(
        tester,
        (context) =>
            AppToast.show(context, 'رسالة مكررة', type: AppToastType.info),
      );

      await tester.tap(find.text('show'));
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      expect(find.text('رسالة مكررة'), findsOneWidget);

      await tester.tap(find.text('show'));
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      expect(find.text('رسالة مكررة'), findsOneWidget);
      await clearToast(tester);
    });

    testWidgets('a different message replaces the previous toast', (
      tester,
    ) async {
      var message = 'الرسالة الأولى';
      await pumpToast(
        tester,
        (context) => AppToast.show(context, message, type: AppToastType.info),
      );

      await tester.tap(find.text('show'));
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      expect(find.text('الرسالة الأولى'), findsOneWidget);

      message = 'الرسالة الثانية';
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle(const Duration(milliseconds: 16));

      expect(find.text('الرسالة الأولى'), findsNothing);
      expect(find.text('الرسالة الثانية'), findsOneWidget);
      await clearToast(tester);
    });

    testWidgets('bar color matches the toast type', (tester) async {
      var type = AppToastType.success;
      var message = 'لون النجاح';
      await pumpToast(
        tester,
        (context) => AppToast.show(context, message, type: type),
      );

      final cases = <(AppToastType, String, Color)>[
        (AppToastType.success, 'لون النجاح', AppColorsCommon.successColor),
        (AppToastType.error, 'لون الخطأ', AppColorsLight.errorText),
        (AppToastType.info, 'لون المعلومة', AppColorsCommon.infoColor),
      ];
      for (final (caseType, caseMessage, expectedColor) in cases) {
        type = caseType;
        message = caseMessage;
        await tester.tap(find.text('show'));
        await tester.pumpAndSettle(const Duration(milliseconds: 16));

        expect(find.text(caseMessage), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (widget) => widget is ColoredBox && widget.color == expectedColor,
          ),
          findsOneWidget,
        );
        await clearToast(tester);
      }
    });
  });
}

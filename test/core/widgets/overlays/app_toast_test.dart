import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/cards/app_inset_card.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:toastification/toastification.dart';

void main() {
  testWidgets('AppToast renders AppInsetCard with side bar and message', (
    tester,
  ) async {
    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) {
            AppSize.init(context);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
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
                  onPressed: () => AppToast.show(
                    context,
                    'تم النسخ بنجاح',
                    type: AppToastType.success,
                  ),
                  child: const Text('show'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();

    expect(find.byType(AppInsetCard), findsOneWidget);
    expect(find.text('تم النسخ بنجاح'), findsOneWidget);

    // Let autoCloseDuration elapse cleanly so no pending timers remain.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}

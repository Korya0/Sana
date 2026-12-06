import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/features/quran/presentation/widgets/quran_error_content.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, widget) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: widget ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('error state forwards fillHeight to the shared error view', (
    tester,
  ) async {
    await _pump(
      tester,
      const QuranErrorContent(
        message: AppStrings.quranInitError,
        onRetry: null,
        fillHeight: 800,
      ),
    );

    final error = tester.widget<QuranErrorContent>(
      find.byType(QuranErrorContent),
    );
    expect(error.fillHeight, 800);
  });

  testWidgets('error state does not scroll when its content fits', (
    tester,
  ) async {
    await _pump(
      tester,
      const QuranErrorContent(
        message: AppStrings.quranInitError,
        fillHeight: 900,
      ),
    );

    expect(
      find.byType(Scrollable),
      findsNothing,
      reason: 'embedded error state must not add a nested scroll view',
    );
  });
}

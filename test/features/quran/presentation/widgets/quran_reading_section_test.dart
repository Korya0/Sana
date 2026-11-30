import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(320, 640),
}) async {
  tester.view.physicalSize = size;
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
      home: const Scaffold(body: QuranReadingSection()),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('renders the four reading section labels', (tester) async {
    await _pump(tester);

    for (final label in [
      AppStrings.quranReadingTitle,
      AppStrings.quranStartReading,
      AppStrings.quranIndex,
      AppStrings.quranSearch,
      AppStrings.quranBookmarks,
    ]) {
      expect(find.text(label), findsWidgets, reason: 'missing $label');
    }
  });

  testWidgets('every reading action keeps the unscaled 48px tap floor', (
    tester,
  ) async {
    await _pump(tester);

    final pressables = find.byType(AppPressable);
    expect(pressables, findsNWidgets(4));
    for (var index = 0; index < 4; index++) {
      final size = tester.getSize(pressables.at(index));
      expect(size.width, greaterThanOrEqualTo(AppConstants.minTapTarget));
      expect(size.height, greaterThanOrEqualTo(AppConstants.minTapTarget));
    }
  });
}

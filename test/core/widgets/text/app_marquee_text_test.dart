import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppMarqueeText', () {
    Widget buildTestWidget({
      required String text,
      double width = 80,
      TextDirection textDirection = TextDirection.rtl,
      bool reduceMotion = false,
    }) => localeApp(
      home: Directionality(
        textDirection: textDirection,
        child: Builder(
          builder: (context) {
            AppSize.init(context);
            final child = Scaffold(
              body: Center(
                child: SizedBox(
                  width: width,
                  child: AppMarqueeText(
                    text: text,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
            );
            if (!reduceMotion) return child;
            return MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: child,
            );
          },
        ),
      ),
    );

    testWidgets('renders static text if content fits width', (tester) async {
      await tester.pumpWidget(buildTestWidget(text: 'ذكر', width: 300));
      await tester.pumpAndSettle();

      expect(find.text('ذكر'), findsOneWidget);
    });

    testWidgets('renders scrolling seamless dual copies when text overflows', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(text: 'أذكار الصباح والمساء الطويلة جداً', width: 60),
      );
      await tester.pump();

      // Two copies are in the tree for seamless wrap-around loop
      expect(find.text('أذكار الصباح والمساء الطويلة جداً'), findsNWidgets(2));

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable),
      );
      // Still inside the initial pause: the offset has not moved yet.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
      final start = scrollable.position.pixels;

      // Past the pause, the offset advances as the text travels.
      await tester.pump(const Duration(seconds: 3));
      final middle = scrollable.position.pixels;
      await tester.pump(const Duration(seconds: 2));

      expect(middle, greaterThan(start));
      expect(scrollable.position.pixels, greaterThan(middle));
    });

    testWidgets('renders one static copy when reduce motion is on', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          text: 'أذكار الصباح والمساء الطويلة جداً',
          width: 60,
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(find.text('أذكار الصباح والمساء الطويلة جداً'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(Scrollable), findsNothing);
    });
  });
}

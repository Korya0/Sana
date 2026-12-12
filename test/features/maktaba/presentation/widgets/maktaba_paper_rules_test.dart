import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_hairline.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_ornament_divider.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  group('MaktabaOrnamentDivider', () {
    for (final entry in <String, MaktabaReaderColors>{
      'light': MaktabaReaderColors.light,
      'dark': MaktabaReaderColors.dark,
    }.entries) {
      testWidgets('the paper rules use the hairline token in ${entry.key}', (
        tester,
      ) async {
        final palette = entry.value;
        await tester.pumpWidget(
          localeApp(
            home: Scaffold(
              backgroundColor: palette.paper,
              body: MaktabaOrnamentDivider(palette: palette),
            ),
          ),
        );
        await tester.pump();

        final rules = find.byType(MaktabaHairline);
        expect(rules, findsNWidgets(2));
        for (final element in rules.evaluate()) {
          final line = tester.widget<Container>(
            find.descendant(
              of: find.byWidget(element.widget),
              matching: find.byType(Container),
            ),
          );
          expect(line.color, palette.hairline);
          expect(line.color, isNot(palette.accent));
        }

        // The ornament keeps its diamond shape: in a one-pixel box it was
        // squashed into a bright accent bar across the rule.
        final diamond = find.byWidgetPredicate(
          (widget) => widget is Container && widget.constraints?.maxWidth == 5,
        );
        expect(diamond, findsOneWidget);
        final size = tester.getSize(diamond);
        expect(size.height, greaterThanOrEqualTo(4));
        expect(size.width, greaterThanOrEqualTo(4));
      });
    }
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_section_header.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('AppSectionHeader', () {
    testWidgets('renders the title with no trailing widget', (tester) async {
      await _pump(tester, const AppSectionHeader(title: 'Section'));

      expect(find.text('Section'), findsOneWidget);
    });

    testWidgets('renders the trailing action when provided', (tester) async {
      await _pump(
        tester,
        const AppSectionHeader(
          title: 'Section',
          trailing: Text('action'),
        ),
      );

      expect(find.text('Section'), findsOneWidget);
      expect(find.text('action'), findsOneWidget);
    });
  });
}

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, widget) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: widget!);
    },
    home: Scaffold(body: child),
  ),
);

import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/navigation/app_bottom_nav_bar.dart';
import 'package:sana/core/widgets/navigation/bottom_nav_tab_config.dart';

import '../../../helpers/locale_app_harness.dart';

const _tabs = [
  BottomNavTabConfig(label: 'الرئيسية', icon: AppIcons.home),
  BottomNavTabConfig(label: 'الأذكار', icon: AppIcons.azkar),
  BottomNavTabConfig(label: 'الإعدادات', icon: AppIcons.settings),
];

void main() {
  group('AppBottomNavBar', () {
    testWidgets('reports the tapped tab index', (tester) async {
      final selected = <int>[];
      await _pump(tester, currentIndex: 0, onTabSelected: selected.add);

      await tester.tap(find.text('الأذكار'));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.tap(find.text('الإعدادات'));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.tap(find.text('الرئيسية'));
      await tester.pump(const Duration(milliseconds: 110));

      expect(selected, [1, 2, 0]);
    });

    testWidgets('marks only the current tab as selected in semantics', (
      tester,
    ) async {
      await _pump(tester, currentIndex: 1, onTabSelected: (_) {});

      final handle = tester.ensureSemantics();
      for (var index = 0; index < _tabs.length; index++) {
        final node = tester.getSemantics(
          find
              .ancestor(
                of: find.text(_tabs[index].label),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(
          node.flagsCollection.isSelected == Tristate.isTrue,
          index == 1,
          reason: _tabs[index].label,
        );
      }
      handle.dispose();
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, currentIndex: 0, onTabSelected: (_) {});
      await tester.pump();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      handle.dispose();
    });
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required int currentIndex,
  required ValueChanged<int> onTabSelected,
}) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, child) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: child!);
    },
    home: Scaffold(
      bottomNavigationBar: AppBottomNavBar(
        tabs: _tabs,
        currentIndex: currentIndex,
        onTabSelected: onTabSelected,
      ),
    ),
  ),
);

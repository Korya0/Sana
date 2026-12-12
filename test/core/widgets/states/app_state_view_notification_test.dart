import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';

import '../../../helpers/locale_app_harness.dart';
import '../../../helpers/scroll_assertions.dart';

Widget _pump(
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
}) => localeApp(
  theme: AppTheme.light,
  home: Builder(
    builder: (context) {
      AppSize.init(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child,
        ),
      );
    },
  ),
);

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

// Production sheets wrap their content in a SingleChildScrollView inside
// AppBottomSheet (see _StatusSheet and the salawat permission sheet), so
// scroll cases open the real sheet to get a Scrollable to assert against.
Future<void> _pumpInSheet(
  WidgetTester tester,
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await tester.pumpWidget(
    _pump(
      Builder(
        builder: (context) => TextButton(
          onPressed: () {
            unawaited(
              AppBottomSheet.show<void>(
                context: context,
                child: SingleChildScrollView(child: child),
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
      textScaler: textScaler,
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('AppStateView', () {
    testWidgets('permission state shows rationale and allow action', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _pump(
          AppStateView.notificationPermission(onAllow: () => tapped = true),
        ),
      );

      expect(find.byType(AppStateView), findsOneWidget);
      expect(find.text(AppStrings.notificationPermissionTitle), findsOneWidget);
      expect(find.text(AppStrings.notificationAllow), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, isTrue);
    });

    testWidgets('denied state shows title, steps and settings action', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _pump(
          AppStateView.notificationDenied(
            onOpenSettings: () => tapped = true,
          ),
        ),
      );

      expect(find.text(AppStrings.notificationDeniedTitle), findsOneWidget);
      expect(
        find.text(AppStrings.permissionDeniedOpenSettings),
        findsOneWidget,
      );
      expect(find.text(AppStrings.permissionDeniedAllow), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, isTrue);
    });

    testWidgets('battery state shows guidance and settings action', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _pump(
          AppStateView.batteryOptimization(
            onOpenSettings: () => tapped = true,
          ),
        ),
      );

      expect(find.text(AppStrings.batteryOptimizationTitle), findsOneWidget);
      expect(find.text(AppStrings.batteryOptimizationStep), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, isTrue);
    });

    testWidgets('exact alarm state shows explanation and settings action', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _pump(
          AppStateView.exactAlarm(onOpenSettings: () => tapped = true),
        ),
      );

      expect(find.text(AppStrings.exactAlarmTitle), findsOneWidget);
      expect(find.text(AppStrings.exactAlarmMessage), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, isTrue);
    });

    for (final size in <Size>[
      const Size(320, 640),
      const Size(400, 900),
    ]) {
      testWidgets('permission state does not scroll in a sheet at $size', (
        tester,
      ) async {
        _setViewport(tester, size);

        await _pumpInSheet(
          tester,
          AppStateView.notificationPermission(onAllow: () {}),
        );

        expect(
          find.byType(SingleChildScrollView),
          findsOneWidget,
          reason: 'the production sheet provides the scroll path',
        );
        expectNoExtraScroll(
          tester,
          reason: 'notification state must not scroll when all content fits',
        );
      });
    }

    final states = <String, Widget Function(VoidCallback)>{
      'permission': (callback) =>
          AppStateView.notificationPermission(onAllow: callback),
      'denied': (callback) =>
          AppStateView.notificationDenied(onOpenSettings: callback),
      'battery': (callback) =>
          AppStateView.batteryOptimization(onOpenSettings: callback),
      'exact': (callback) => AppStateView.exactAlarm(onOpenSettings: callback),
    };

    for (final entry in states.entries) {
      for (final size in <Size>[
        const Size(320, 640),
        const Size(400, 900),
      ]) {
        testWidgets('${entry.key} state does not scroll at $size', (
          tester,
        ) async {
          _setViewport(tester, size);
          await _pumpInSheet(tester, entry.value(() {}));
          expectNoExtraScroll(
            tester,
            reason: 'notification state must not scroll when all content fits',
          );
        });

        testWidgets(
          '${entry.key} state does not scroll at $size with 1.5 text',
          (
            tester,
          ) async {
            _setViewport(tester, size);
            await _pumpInSheet(
              tester,
              entry.value(() {}),
              textScaler: const TextScaler.linear(1.5),
            );
            expectNoExtraScroll(
              tester,
              reason:
                  'notification state must not scroll when all content fits',
            );
          },
        );
      }
    }
  });
}

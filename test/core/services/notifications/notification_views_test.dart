import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';
import 'package:sana/core/services/notifications/notification_state_view.dart';

Widget _pump(
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
}) =>
    MaterialApp(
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

Future<void> _expectNoScroll(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final positions = find.byType(Scrollable).evaluate().map(
        (element) => (element.widget as Scrollable).controller?.position,
      );
  for (final position in positions) {
    if (position != null) {
      expect(
        position.extentAfter,
        0.0,
        reason: 'notification state must not scroll when all content fits',
      );
    }
  }
}

void main() {
  testWidgets('permission state shows rationale and allow action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _pump(
        NotificationStateView.permission(onAllow: () => tapped = true),
      ),
    );

    expect(find.byType(AppStateView), findsOneWidget);
    expect(find.text(AppStrings.notificationPermissionTitle), findsOneWidget);
    expect(find.text(AppStrings.notificationAllow), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tapped, isTrue);
  });

  testWidgets('denied state shows title, steps and settings action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _pump(
        NotificationStateView.denied(onOpenSettings: () => tapped = true),
      ),
    );

    expect(find.text(AppStrings.notificationDeniedTitle), findsOneWidget);
    expect(find.text(AppStrings.notificationDeniedStep1), findsOneWidget);
    expect(find.text(AppStrings.notificationDeniedStep4), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tapped, isTrue);
  });

  testWidgets('battery state shows guidance and settings action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _pump(
        NotificationStateView.battery(onOpenSettings: () => tapped = true),
      ),
    );

    expect(find.text(AppStrings.batteryOptimizationTitle), findsOneWidget);
    expect(find.text(AppStrings.batteryOptimizationStep), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tapped, isTrue);
  });

  testWidgets('exact alarm state shows explanation and settings action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _pump(
        NotificationStateView.exact(onOpenSettings: () => tapped = true),
      ),
    );

    expect(find.text(AppStrings.exactAlarmTitle), findsOneWidget);
    expect(find.text(AppStrings.exactAlarmMessage), findsOneWidget);

    await tester.tap(find.byType(AppPrimaryButton));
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
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _pump(NotificationStateView.permission(onAllow: () {})),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(SingleChildScrollView),
        findsNothing,
        reason: 'small permission state must not add a scroller inside a sheet',
      );
      for (final position in find.byType(Scrollable).evaluate().map(
            (element) => (element.widget as Scrollable).controller?.position,
          )) {
        if (position != null) {
          expect(
            position.extentAfter,
            0.0,
            reason: 'small permission state must not scroll inside a sheet',
          );
        }
      }
    });
  }

  final states = <String, Widget Function(VoidCallback)>{
    'permission': (callback) =>
        NotificationStateView.permission(onAllow: callback),
    'denied': (callback) =>
        NotificationStateView.denied(onOpenSettings: callback),
    'battery': (callback) =>
        NotificationStateView.battery(onOpenSettings: callback),
    'exact': (callback) =>
        NotificationStateView.exact(onOpenSettings: callback),
  };

  for (final entry in states.entries) {
    for (final size in <Size>[
      const Size(320, 640),
      const Size(400, 900),
    ]) {
      testWidgets('${entry.key} state does not scroll at $size', (tester) async {
        _setViewport(tester, size);
        await tester.pumpWidget(_pump(entry.value(() {})));
        await _expectNoScroll(tester);
      });

      testWidgets('${entry.key} state does not scroll at $size with 1.5 text', (
        tester,
      ) async {
        _setViewport(tester, size);
        await tester.pumpWidget(
          _pump(
            entry.value(() {}),
            textScaler: const TextScaler.linear(1.5),
          ),
        );
        await _expectNoScroll(tester);
      });
    }
  }
}

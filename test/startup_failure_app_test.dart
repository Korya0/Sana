import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/startup_failure_app.dart';
import 'package:skeletonizer/skeletonizer.dart';

void main() {
  group('StartupFailureApp', () {
    testWidgets('shows the unified error state with a retry action', (
      tester,
    ) async {
      await tester.pumpWidget(
        StartupFailureApp(onRetry: () async => false, onInitialized: () {}),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.errorWidgetTitle), findsOneWidget);
      expect(find.text(AppStrings.startupFailureMessage), findsOneWidget);
      expect(find.text(AppStrings.tryAgain), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.byWidgetPredicate((widget) => widget is Skeletonizer),
        findsNothing,
      );
    });

    testWidgets('retry success hands off to the real app', (tester) async {
      var retryCalls = 0;
      var initializedCalls = 0;

      await tester.pumpWidget(
        StartupFailureApp(
          onRetry: () async {
            retryCalls++;
            return false;
          },
          onInitialized: () => initializedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(retryCalls, 1);
      expect(initializedCalls, 0);
      expect(find.text(AppStrings.startupFailureMessage), findsOneWidget);
      expect(find.text(AppStrings.tryAgain), findsOneWidget);
    });

    testWidgets('successful retry runs the app initializer callback', (
      tester,
    ) async {
      var retryCalls = 0;
      var initializedCalls = 0;

      await tester.pumpWidget(
        StartupFailureApp(
          onRetry: () async {
            retryCalls++;
            return true;
          },
          onInitialized: () => initializedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(retryCalls, 1);
      expect(initializedCalls, 1);
    });

    testWidgets('shows the skeletonized error state while a retry runs', (
      tester,
    ) async {
      final completer = Completer<bool>();
      var initializedCalls = 0;

      await tester.pumpWidget(
        StartupFailureApp(
          onRetry: () => completer.future,
          onInitialized: () => initializedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.tryAgain));
      // Elapse the pressable's minimum-visible window so the tap fires.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();

      expect(
        find.byWidgetPredicate((widget) => widget is Skeletonizer),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);

      completer.complete(false);
      await tester.pumpAndSettle();

      expect(initializedCalls, 0);
      expect(
        find.byWidgetPredicate((widget) => widget is Skeletonizer),
        findsNothing,
      );
      expect(find.text(AppStrings.tryAgain), findsOneWidget);
    });
  });
}

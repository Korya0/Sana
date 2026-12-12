import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/overlays/app_overlay_motion.dart';

import '../../../helpers/locale_app_harness.dart';

Future<Widget> _pump(
  WidgetTester tester, {
  required Widget Function(BuildContext context) builder,
  bool disableAnimations = false,
}) async {
  final child = Builder(builder: builder);
  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, widget) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: widget!,
          ),
        );
      },
      home: Scaffold(body: child),
    ),
  );
  return child;
}

void main() {
  group('AppOverlayMotion', () {
    testWidgets('curves are the shared tokens and durations are tokenized', (
      tester,
    ) async {
      AnimationStyle? dialogStyle;
      AnimationStyle? sheetStyle;
      Duration? toastDuration;

      await _pump(
        tester,
        builder: (context) {
          dialogStyle = AppOverlayMotion.dialogAnimationStyle(context);
          sheetStyle = AppOverlayMotion.bottomSheetAnimationStyle(context);
          toastDuration = AppOverlayMotion.toastAnimationDuration(context);
          return const SizedBox.shrink();
        },
      );

      expect(AppOverlayMotion.enterCurve, AppCurves.easeOutCubic);
      expect(AppOverlayMotion.exitCurve, AppCurves.easeInCubic);
      expect(dialogStyle?.duration, AppDurations.ms200);
      expect(dialogStyle?.reverseDuration, AppDurations.ms150);
      expect(dialogStyle?.curve, AppOverlayMotion.enterCurve);
      expect(dialogStyle?.reverseCurve, AppOverlayMotion.exitCurve);
      expect(sheetStyle?.duration, AppDurations.ms300);
      expect(sheetStyle?.reverseDuration, AppDurations.ms200);
      expect(toastDuration, AppDurations.ms200);
    });

    testWidgets('durations are zero when animations are disabled', (
      tester,
    ) async {
      AnimationStyle? dialogStyle;
      Duration? toastDuration;

      await _pump(
        tester,
        disableAnimations: true,
        builder: (context) {
          dialogStyle = AppOverlayMotion.dialogAnimationStyle(context);
          toastDuration = AppOverlayMotion.toastAnimationDuration(context);
          return const SizedBox.shrink();
        },
      );

      expect(dialogStyle?.duration, Duration.zero);
      expect(dialogStyle?.reverseDuration, Duration.zero);
      expect(toastDuration, Duration.zero);
    });

    // The popup's own FadeTransition is the nearest FadeTransition
    // ancestor; framework ancestors above it also carry completed ones.
    double fadeOpacity(WidgetTester tester) => tester
        .widgetList<FadeTransition>(
          find.ancestor(
            of: find.text('popup'),
            matching: find.byType(FadeTransition),
          ),
        )
        .first
        .opacity
        .value;

    testWidgets('popup transition is instant when animations are disabled', (
      tester,
    ) async {
      await _pump(
        tester,
        disableAnimations: true,
        builder: (context) =>
            AppOverlayMotion.popupTransition(context, const Text('popup')),
      );
      await tester.pump();

      expect(fadeOpacity(tester), AppConstants.opacityFull);
    });

    testWidgets('popup transition animates in when animations are enabled', (
      tester,
    ) async {
      await _pump(
        tester,
        builder: (context) =>
            AppOverlayMotion.popupTransition(context, const Text('popup')),
      );
      await tester.pump();

      expect(fadeOpacity(tester), AppConstants.opacityTransparent);

      await tester.pump(AppDurations.ms200);
      expect(fadeOpacity(tester), AppConstants.opacityFull);
    });
  });
}

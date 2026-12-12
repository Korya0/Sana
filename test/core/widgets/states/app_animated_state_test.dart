import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/states/app_state_animated.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppAnimatedState (direct)', () {
    testWidgets('renders title, steps and action after the reveal', (
      tester,
    ) async {
      var pressed = false;
      await _pump(
        tester,
        AppAnimatedState(
          icon: AppIcons.error,
          title: 'Something failed',
          message: 'details',
          steps: const ['first step', 'second step'],
          buttonLabel: 'Retry',
          onPressed: () => pressed = true,
          secondaryButtonLabel: null,
          onSecondaryPressed: null,
          variant: AppStateVariant.screen,
          fillHeight: 600,
        ),
      );

      expect(find.byType(AppAnimatedState), findsOneWidget);
      expect(find.text('Something failed'), findsOneWidget);
      expect(find.text('details'), findsOneWidget);
      expect(find.text('first step'), findsOneWidget);
      expect(find.text('second step'), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);

      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(pressed, isTrue);
    });

    testWidgets('is fully revealed at first pump when motion is disabled', (
      tester,
    ) async {
      await _pump(
        tester,
        const AppAnimatedState(
          icon: AppIcons.error,
          title: 'Something failed',
          message: null,
          steps: [],
          buttonLabel: null,
          onPressed: null,
          secondaryButtonLabel: null,
          onSecondaryPressed: null,
          variant: AppStateVariant.screen,
          fillHeight: 600,
        ),
        disableAnimations: true,
      );
      await tester.pump();

      final opacity = tester
          .widgetList<FadeTransition>(
            find.ancestor(
              of: find.text('Something failed'),
              matching: find.byType(FadeTransition),
            ),
          )
          .first
          .opacity
          .value;
      expect(opacity, 1);
    });
  });
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool disableAnimations = false,
}) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, widget) {
      AppSize.init(context);
      return MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: Directionality(textDirection: TextDirection.rtl, child: widget!),
      );
    },
    home: Scaffold(body: child),
  ),
);

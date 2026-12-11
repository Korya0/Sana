import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_strip.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';

import '../../../helpers/scroll_assertions.dart';

Widget _wrap(
  Widget child, {
  TextScaler textScaler = TextScaler.noScaling,
  bool disableAnimations = false,
}) => MaterialApp(
  theme: AppTheme.light,
  home: Builder(
    builder: (context) {
      AppSize.init(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: textScaler,
            disableAnimations: disableAnimations,
          ),
          child: child,
        ),
      );
    },
  ),
);

void _setViewport(WidgetTester tester, Size size, {double topInset = 0}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(
    left: 0,
    top: topInset,
    right: 0,
    bottom: topInset > 0 ? 34 : 0,
  );
  addTearDown(tester.view.reset);
}

void main() {
  group('AppStateView', () {
    test('buttonLabel and onPressed must be paired', () {
      expect(
        () => AppStateView(
          icon: AppIcons.empty,
          title: AppStrings.emptyTitle,
          buttonLabel: AppStrings.tryAgain,
        ),
        throwsAssertionError,
      );
      expect(
        () => AppStateView(
          icon: AppIcons.empty,
          title: AppStrings.emptyTitle,
          onPressed: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets(
      'all variants render title, message, step and a working button',
      (
        tester,
      ) async {
        for (final variant in AppStateVariant.values) {
          var pressed = false;
          await tester.pumpWidget(
            _wrap(
              Scaffold(
                body: AppStateView(
                  variant: variant,
                  icon: AppIcons.error,
                  title: AppStrings.errorWidgetTitle,
                  message: AppStrings.qiblaFlatSurfaceGuidance,
                  steps: const [AppStrings.qiblaPermissionStep1],
                  buttonLabel: AppStrings.tryAgain,
                  onPressed: () => pressed = true,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(AppStrings.errorWidgetTitle), findsOneWidget);
          expect(
            find.text(AppStrings.qiblaFlatSurfaceGuidance),
            findsOneWidget,
          );
          expect(find.text(AppStrings.qiblaPermissionStep1), findsOneWidget);
          expect(find.text('1'), findsOneWidget);
          expect(find.byType(AppButton), findsOneWidget);

          final context = tester.element(find.byType(AppStateView));
          final icon = tester.widget<Icon>(find.byIcon(AppIcons.error));
          final expectedSize =
              (variant == AppStateVariant.screen ||
                  variant == AppStateVariant.sheet)
              ? AppSize.icon48
              : AppSize.icon32;
          expect(icon.size, expectedSize);
          expect(icon.color, context.color.iconBrand);

          await tester.tap(find.byType(AppButton));
          await tester.pump(const Duration(milliseconds: 200));
          expect(pressed, isTrue);
        }
      },
    );

    testWidgets('named constructors configure expected icons and titles', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: AppStateView.empty(
              variant: AppStateVariant.inline,
              message: AppStrings.azkarEmpty,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.empty), findsOneWidget);
      expect(find.text(AppStrings.emptyTitle), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppStateView.error(
              variant: AppStateVariant.inline,
              message: AppStrings.azkarLoadError,
              onRetry: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.error), findsOneWidget);
      expect(find.text(AppStrings.errorWidgetTitle), findsOneWidget);
      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, isTrue);

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppStateView.microphonePermission(onAllow: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.microphonePermissionTitle), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppStateView.microphoneDenied(onOpenSettings: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.microphoneDeniedTitle), findsOneWidget);
    });

    testWidgets('sheet, dialog, and inline never add a scroll view', (
      tester,
    ) async {
      for (final variant in [
        AppStateVariant.sheet,
        AppStateVariant.dialog,
        AppStateVariant.inline,
      ]) {
        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: AppStateView(
                variant: variant,
                icon: AppIcons.location,
                title: AppStrings.qiblaPermissionTitle,
                steps: const [
                  AppStrings.qiblaPermissionStep1,
                  AppStrings.qiblaPermissionStep2,
                ],
                buttonLabel: AppStrings.qiblaAllow,
                onPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SingleChildScrollView), findsNothing);
      }
    });

    for (final size in <Size>[
      const Size(320, 640),
      const Size(400, 900),
      const Size(800, 1200),
      const Size(600, 1000),
    ]) {
      for (final topInset in <double>[0, 47]) {
        testWidgets(
          'screen variant does not scroll when content fits ($size, topInset: $topInset)',
          (tester) async {
            _setViewport(tester, size, topInset: topInset);

            await tester.pumpWidget(
              _wrap(
                Scaffold(
                  body: CustomScrollView(
                    slivers: [
                      const CommonSliverAppBar(title: AppStrings.qiblaHeader),
                      SliverLayoutBuilder(
                        builder: (context, constraints) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppStateView(
                            icon: AppIcons.location,
                            title: AppStrings.qiblaPermissionTitle,
                            steps: const [
                              AppStrings.qiblaPermissionStep1,
                              AppStrings.qiblaPermissionStep2,
                            ],
                            buttonLabel: AppStrings.qiblaAllow,
                            onPressed: () {},
                            fillHeight: constraints.remainingPaintExtent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                textScaler: const TextScaler.linear(1.5),
              ),
            );
            await tester.pumpAndSettle();

            expectNoExtraScroll(
              tester,
              reason: 'fitting AppStateView must not scroll',
            );
          },
        );
      }
    }

    testWidgets('screen variant still scrolls when content is genuinely tall', (
      tester,
    ) async {
      _setViewport(tester, const Size(320, 640));

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: CustomScrollView(
              slivers: [
                const CommonSliverAppBar(title: AppStrings.qiblaHeader),
                SliverLayoutBuilder(
                  builder: (context, constraints) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppStateView(
                      icon: AppIcons.locationOff,
                      title: AppStrings.locationPermissionDeniedTitle,
                      steps: List<String>.generate(25, (i) => 'Step ${i + 1}'),
                      buttonLabel: AppStrings.openSettings,
                      onPressed: () {},
                      fillHeight: constraints.remainingPaintExtent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final hasScroll = find.byType(Scrollable).evaluate().any((element) {
        final position = (element.widget as Scrollable).controller?.position;
        return position != null && position.extentAfter > 0;
      });
      expect(hasScroll, isTrue);
    });

    Widget screenState() => Scaffold(
      body: AppStateView(
        icon: AppIcons.location,
        title: AppStrings.qiblaPermissionTitle,
        steps: const [AppStrings.qiblaPermissionStep1],
        buttonLabel: AppStrings.qiblaAllow,
        onPressed: () {},
      ),
    );

    List<FadeTransition> fades(WidgetTester tester) =>
        tester.widgetList<FadeTransition>(find.byType(FadeTransition)).toList();

    testWidgets('fully revealed at first pump when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(screenState(), disableAnimations: true));
      await tester.pump();

      expect(find.text(AppStrings.qiblaPermissionTitle), findsOneWidget);
      expect(find.text(AppStrings.qiblaPermissionStep1), findsOneWidget);
      final transitions = fades(tester);
      expect(transitions, isNotEmpty);
      for (final transition in transitions) {
        expect(transition.opacity.value, AppConstants.opacityFull);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'not fully revealed at first pump when animations are enabled',
      (
        tester,
      ) async {
        await tester.pumpWidget(_wrap(screenState()));
        await tester.pump();

        final transitions = fades(tester);
        expect(transitions, isNotEmpty);
        expect(
          transitions.every(
            (transition) =>
                transition.opacity.value == AppConstants.opacityFull,
          ),
          isFalse,
          reason: 'the state must animate in when animations are enabled',
        );

        // One step plus the button finishes at 500 ms of staggered windows.
        await tester.pump(const Duration(milliseconds: 700));
        for (final transition in fades(tester)) {
          expect(transition.opacity.value, AppConstants.opacityFull);
        }
      },
    );

    testWidgets('AppStateStrip renders message, icons, and triggers retry', (
      tester,
    ) async {
      var retried = false;

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: AppStateStrip(
              message: AppStrings.tasbeehLoadError,
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.tasbeehLoadError), findsOneWidget);
      expect(find.byIcon(AppIcons.refresh), findsOneWidget);
      expect(find.byIcon(AppIcons.error), findsOneWidget);

      await tester.tap(find.byType(AppStateStrip));
      await tester.pump(const Duration(milliseconds: 200));
      expect(retried, isTrue);
    });

    testWidgets(
      'inline variant renders primary and secondary actions side by side',
      (tester) async {
        var primaryTapped = false;
        var secondaryTapped = false;

        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: AppStateView(
                icon: AppIcons.error,
                title: AppStrings.azkarLoadError,
                buttonLabel: AppStrings.tryAgain,
                onPressed: () => primaryTapped = true,
                secondaryButtonLabel: AppStrings.addCustomAzkar,
                onSecondaryPressed: () => secondaryTapped = true,
                variant: AppStateVariant.inline,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppButton), findsOneWidget);
        expect(find.byType(AppTextButton), findsOneWidget);

        await tester.tap(find.text(AppStrings.tryAgain));
        await tester.pumpAndSettle();
        expect(primaryTapped, isTrue);

        await tester.tap(find.text(AppStrings.addCustomAzkar));
        await tester.pumpAndSettle();
        expect(secondaryTapped, isTrue);
      },
    );

    testWidgets('a long inline label stays inside a narrow card', (
      tester,
    ) async {
      _setViewport(tester, const Size(360, 800));
      // test data
      const longLabel = 'افتح إعدادات الإشعارات من هنا';

      await tester.pumpWidget(
        _wrap(
          Center(
            child: SizedBox(
              width: 200,
              child: AppStateView(
                icon: AppIcons.reminder,
                title: AppStrings.notificationPermissionTitle,
                buttonLabel: longLabel,
                onPressed: () {},
                variant: AppStateVariant.inline,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(longLabel), findsOneWidget);
      // A label wider than the card wraps inside it instead of overflowing
      expect(tester.takeException(), isNull);
    });
  });
}

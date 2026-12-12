import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/message_card.dart';

import 'widget_test_harness.dart';

void main() {
  group('MessageCard', () {
    testWidgets('renders title, subtitle, and degrees in normal tone', (
      tester,
    ) async {
      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaTurnRight,
          subtitle: AppStrings.qiblaTurnGuidance,
          tone: QiblaGuidanceTone.normal,
          remainingDegrees: 45,
        ),
      );

      expect(find.text(AppStrings.qiblaTurnRight), findsOneWidget);
      expect(find.text(AppStrings.qiblaTurnGuidance), findsOneWidget);
      expect(find.text(AppStrings.qiblaDegreesLabel(45)), findsOneWidget);
    });

    testWidgets('shows a neutral icon instead of degrees without a heading', (
      tester,
    ) async {
      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaWaitingForHeading,
          subtitle: AppStrings.qiblaWaitingForHeadingGuidance,
          tone: QiblaGuidanceTone.normal,
          remainingDegrees: null,
        ),
      );

      expect(find.byIcon(AppIcons.compass), findsOneWidget);
      expect(find.text(AppStrings.qiblaDegreesLabel(0)), findsNothing);
    });

    testWidgets('renders checkmark in success and error icon in error tone', (
      tester,
    ) async {
      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaFacing,
          subtitle: AppStrings.qiblaHoldInDirection,
          tone: QiblaGuidanceTone.success,
          remainingDegrees: 0,
        ),
      );
      expect(find.byIcon(AppIcons.checkCircle), findsOneWidget);

      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaLowAccuracy,
          subtitle: AppStrings.qiblaFlatSurfaceGuidance,
          tone: QiblaGuidanceTone.error,
          remainingDegrees: 22,
        ),
      );
      expect(find.byIcon(AppIcons.error), findsOneWidget);
    });

    testWidgets('success, error and normal tones use distinct title colors', (
      tester,
    ) async {
      final colors = <Color?>[];
      for (final tone in QiblaGuidanceTone.values) {
        await pumpQiblaWidget(
          tester,
          QiblaMessageCard(
            title: AppStrings.qiblaTurnRight,
            subtitle: AppStrings.qiblaTurnGuidance,
            tone: tone,
            remainingDegrees: 15,
          ),
        );
        colors.add(
          tester
              .widget<Text>(find.text(AppStrings.qiblaTurnRight))
              .style!
              .color,
        );
      }

      expect(colors.toSet().length, 3);
    });

    testWidgets('rapid tone bounces do not throw duplicate key errors', (
      tester,
    ) async {
      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaTurnRight,
          subtitle: AppStrings.qiblaTurnGuidance,
          tone: QiblaGuidanceTone.normal,
          remainingDegrees: 30,
        ),
      );

      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaLowAccuracy,
          subtitle: AppStrings.qiblaFlatSurfaceGuidance,
          tone: QiblaGuidanceTone.error,
          remainingDegrees: 30,
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));

      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaTurnRight,
          subtitle: AppStrings.qiblaTurnGuidance,
          tone: QiblaGuidanceTone.normal,
          remainingDegrees: 30,
        ),
        settle: false,
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
    });

    testWidgets('fits a scaled small screen', (tester) async {
      await pumpQiblaWidget(
        tester,
        const QiblaMessageCard(
          title: AppStrings.qiblaLowAccuracy,
          subtitle: AppStrings.qiblaFlatSurfaceGuidance,
          tone: QiblaGuidanceTone.error,
          remainingDegrees: 12,
        ),
        size: const Size(320, 640),
        textScaler: const TextScaler.linear(1.5),
      );

      expect(find.byType(QiblaMessageCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

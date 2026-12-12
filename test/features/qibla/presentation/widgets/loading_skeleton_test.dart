import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/qibla/presentation/widgets/loading_skeleton.dart';
import 'package:sana/features/qibla/presentation/widgets/message_card.dart';

import 'widget_test_harness.dart';

void main() {
  group('LoadingSkeleton', () {
    testWidgets('renders hidden real card and shimmer shader', (tester) async {
      await pumpQiblaWidget(
        tester,
        const QiblaLoadingSkeleton(),
        settle: false,
      );
      await tester.pump();

      expect(find.byType(QiblaLoadingSkeleton), findsOneWidget);
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(
        find.byType(QiblaMessageCard, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('stops shimmer under reduce motion', (tester) async {
      await pumpQiblaWidget(
        tester,
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: QiblaLoadingSkeleton(),
        ),
        settle: false,
      );
      await tester.pump();

      expect(find.byType(QiblaLoadingSkeleton), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits a scaled small screen', (tester) async {
      await pumpQiblaWidget(
        tester,
        const QiblaLoadingSkeleton(),
        size: const Size(320, 640),
        textScaler: const TextScaler.linear(1.5),
        settle: false,
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}

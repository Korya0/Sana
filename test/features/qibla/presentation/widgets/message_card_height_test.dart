import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/message_card.dart';

import 'widget_test_harness.dart';

QiblaEntity _entity({
  required double direction,
  required double heading,
  double tilt = 0,
  bool lowAccuracy = false,
}) => QiblaEntity(
  direction: direction,
  distanceKm: 0,
  location: const QiblaLocation(latitude: 21.4225, longitude: 39.8262),
  phoneHeading: heading,
  tilt: tilt,
  isLowAccuracy: lowAccuracy,
);

Widget _card(QiblaEntity entity) {
  final state = QiblaCompass(entity: entity);
  return QiblaMessageCard(
    title: state.guidanceTitle,
    subtitle: state.guidanceSubtitle,
    tone: state.guidanceTone,
    remainingDegrees: entity.remainingDegrees,
  );
}

void main() {
  group('MessageCardHeight', () {
    testWidgets('card keeps consistent height across all 5 states', (
      tester,
    ) async {
      final entities = <QiblaEntity>[
        _entity(direction: 0, heading: 0), // facing
        _entity(direction: 45, heading: 0), // turn right
        _entity(direction: 338, heading: 0), // turn left
        _entity(direction: 45, heading: 0, lowAccuracy: true), // low accuracy
        _entity(direction: 45, heading: 0, tilt: 30), // not flat
      ];

      final heights = <double>{};
      for (final entity in entities) {
        await pumpQiblaWidget(
          tester,
          SizedBox(width: 360, child: _card(entity)),
          size: const Size(400, 900),
        );
        heights.add(tester.getSize(find.byType(QiblaMessageCard)).height);
      }

      expect(heights.length, 1);
    });

    testWidgets('card grows with a much longer message', (tester) async {
      await pumpQiblaWidget(
        tester,
        SizedBox(width: 320, child: _card(_entity(direction: 0, heading: 0))),
        size: const Size(320, 640),
      );
      final shortHeight = tester.getSize(find.byType(QiblaMessageCard)).height;

      await pumpQiblaWidget(
        tester,
        const SizedBox(
          width: 320,
          child: QiblaMessageCard(
            title: AppStrings.qiblaUnsupportedMessage,
            subtitle:
                '${AppStrings.qiblaUnsupportedMessage} ${AppStrings.qiblaFlatSurfaceGuidance} '
                '${AppStrings.qiblaFlatSurfaceGuidance} ${AppStrings.qiblaHoldInDirection}',
            tone: QiblaGuidanceTone.normal,
            remainingDegrees: 0,
          ),
        ),
        size: const Size(320, 640),
      );
      final longHeight = tester.getSize(find.byType(QiblaMessageCard)).height;

      expect(longHeight, greaterThan(shortHeight));
    });
  });
}

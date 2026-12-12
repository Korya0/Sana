import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_kaaba_icon.dart';

import '../widget_test_harness.dart';

void main() {
  group('CompassKaabaIcon', () {
    testWidgets('uses brand color, expected size, and circular border', (
      tester,
    ) async {
      await pumpQiblaWidget(tester, const CompassKaabaIcon());

      final context = tester.element(find.byType(CompassKaabaIcon));
      final brand = context.color.iconBrand;
      final icon = tester.widget<Icon>(find.byType(Icon));
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration! as BoxDecoration;
      final border = decoration.border! as Border;

      expect(icon.color, brand);
      expect(icon.size, AppSize.icon24);
      expect(container.constraints!.maxWidth, AppSize.icon34);
      expect(container.constraints!.maxHeight, AppSize.icon34);
      expect(decoration.shape, BoxShape.circle);
      expect(border.top.color, brand);
      expect(border.top.width, AppSize.borderWidth * 2);
    });
  });
}

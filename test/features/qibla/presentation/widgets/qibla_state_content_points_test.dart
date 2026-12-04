import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';

import 'widget_test_harness.dart';

Widget _content(List<String> steps) => AppStateView(
  icon: Icons.info,
  title: AppStrings.qiblaPermissionTitle,
  steps: steps,
  buttonLabel: AppStrings.qiblaAllow,
  onPressed: () {},
  variant: AppStateVariant.sheet,
);

void main() {
  testWidgets('renders every step with a numbered badge in order', (
    tester,
  ) async {
    final steps = <String>[
      AppStrings.qiblaPermissionStep1,
      AppStrings.qiblaPermissionStep2,
    ];

    await pumpQiblaWidget(tester, _content(steps));

    for (var i = 0; i < steps.length; i++) {
      expect(find.text(steps[i]), findsOneWidget);
      expect(find.text('${i + 1}'), findsOneWidget);
    }

    final badges = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
    );
    expect(badges, findsNWidgets(steps.length));
    final context = tester.element(find.byType(AppStateView));
    for (final badge in badges.evaluate()) {
      final decoration = (badge.widget as Container).decoration! as BoxDecoration;
      expect((decoration.border! as Border).top.color, context.color.iconBrand);
    }
    expect(
      tester.getTopLeft(find.text(steps.first)).dy,
      lessThan(tester.getTopLeft(find.text(steps.last)).dy),
    );
  });

  testWidgets('renders nothing for an empty list', (tester) async {
    await pumpQiblaWidget(tester, _content(const []));

    expect(find.text(AppStrings.qiblaPermissionStep1), findsNothing);
    expect(find.text(AppStrings.qiblaPermissionStep2), findsNothing);
  });

  testWidgets('keeps steps readable at small scaled size', (tester) async {
    final steps = <String>[
      AppStrings.qiblaDeniedStep1,
      AppStrings.qiblaDeniedStep2,
      AppStrings.qiblaDeniedStep3,
    ];

    await pumpQiblaWidget(
      tester,
      _content(steps),
      size: const Size(320, 640),
      textScaler: const TextScaler.linear(1.5),
    );

    for (final step in steps) {
      expect(find.text(step), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}

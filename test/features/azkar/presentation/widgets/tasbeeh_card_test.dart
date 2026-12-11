import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_counting_skeleton.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_initial_skeleton.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_dot_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/common/rolling_number_text.dart';

import 'azkar_widget_test_harness.dart';

const List<String> _presets = [
  AppStrings.tasbeehPresetSubhanAllah,
  AppStrings.tasbeehPresetIstighfar,
  AppStrings.tasbeehPresetAlhamdulillah,
];

void main() {
  group('TasbeehCard', () {
    testWidgets('renders initial state with hint, 3 chips, and create action', (
      tester,
    ) async {
      String? picked;
      var created = false;

      await pumpAzkarWidget(
        tester,
        TasbeehCard(
          presets: _presets,
          onCreateTasbeeh: () => created = true,
          onChangeTasbeeh: () {},
          onPresetSelected: (value) => picked = value,
          onCount: () {},
        ),
      );

      expect(find.text(AppStrings.tasbeehTitle), findsOneWidget);
      expect(find.text(AppStrings.addTasbeeh), findsOneWidget);
      expect(find.text(AppStrings.tasbeehHint), findsOneWidget);
      expect(find.text('$tasbeehDotCount'), findsNWidgets(3));

      await tester.tap(find.text(AppStrings.tasbeehPresetIstighfar));
      await tester.pumpAndSettle();
      expect(picked, AppStrings.tasbeehPresetIstighfar);

      await tester.tap(find.text(AppStrings.addTasbeeh));
      await tester.pumpAndSettle();
      expect(created, isTrue);
    });

    testWidgets('renders in-use state with ring, zikr, change, and continue', (
      tester,
    ) async {
      var changed = false;
      var counted = false;

      await pumpAzkarWidget(
        tester,
        TasbeehCard(
          presets: _presets,
          selectedZikr: AppStrings.tasbeehPresetIstighfar,
          count: 21,
          target: 33,
          onCreateTasbeeh: () {},
          onChangeTasbeeh: () => changed = true,
          onPresetSelected: (_) {},
          onCount: () => counted = true,
        ),
      );

      expect(find.text(AppStrings.tasbeehChange), findsOneWidget);
      expect(find.byType(TasbeehDotRing), findsOneWidget);
      expect(
        tester.widget<RollingNumberText>(find.byType(RollingNumberText)).value,
        '21',
      );
      expect(find.text(AppStrings.tasbeehPresetIstighfar), findsOneWidget);
      expect(find.byType(AppPrimaryButton), findsOneWidget);

      await tester.tap(find.text(AppStrings.continueCounting));
      await tester.pumpAndSettle();
      expect(counted, isTrue);

      await tester.tap(find.text(AppStrings.tasbeehChange));
      await tester.pumpAndSettle();
      expect(changed, isTrue);
    });

    testWidgets('switches between initial and in-use states cleanly', (
      tester,
    ) async {
      String? selected;

      await pumpAzkarWidget(
        tester,
        StatefulBuilder(
          builder: (context, setState) => TasbeehCard(
            presets: _presets,
            selectedZikr: selected,
            count: 5,
            target: 33,
            onCreateTasbeeh: () {},
            onChangeTasbeeh: () => setState(() => selected = null),
            onPresetSelected: (value) => setState(() => selected = value),
            onCount: () {},
          ),
        ),
      );

      expect(find.text(AppStrings.tasbeehHint), findsOneWidget);

      await tester.tap(find.text(AppStrings.tasbeehPresetSubhanAllah));
      await tester.pumpAndSettle();

      expect(find.byType(TasbeehDotRing), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      await tester.tap(find.text(AppStrings.tasbeehChange));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.tasbeehHint), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('switches cleanly under reduce motion', (tester) async {
      String? selected;

      await pumpAzkarWidget(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: StatefulBuilder(
            builder: (context, setState) => TasbeehCard(
              presets: _presets,
              selectedZikr: selected,
              count: 12,
              target: 33,
              onCreateTasbeeh: () {},
              onChangeTasbeeh: () => setState(() => selected = null),
              onPresetSelected: (value) => setState(() => selected = value),
              onCount: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text(AppStrings.tasbeehPresetSubhanAllah));
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Tasbeeh skeletons', () {
    testWidgets('initial skeleton (L2) renders real header and ignores taps', (
      tester,
    ) async {
      await pumpAzkarWidget(
        tester,
        const TasbeehInitialSkeleton(presets: _presets),
        settle: false,
      );

      expect(find.byType(IgnorePointer), findsWidgets);
      expect(find.text(AppStrings.tasbeehTitle), findsOneWidget);
      expect(find.text(AppStrings.addTasbeeh), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('counting skeleton (U2) renders real header and empty ring', (
      tester,
    ) async {
      await pumpAzkarWidget(
        tester,
        const TasbeehCountingSkeleton(zikr: AppStrings.tasbeehPresetIstighfar),
        settle: false,
      );

      expect(find.byType(IgnorePointer), findsWidgets);
      expect(find.text(AppStrings.tasbeehChange), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}

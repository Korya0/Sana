import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_item_card.dart';
import 'package:sana/features/azkar/presentation/widgets/tasbeeh/tasbeeh_reader_skeleton.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'azkar_widget_test_harness.dart';

void main() {
  group('TasbeehReaderSkeleton', () {
    testWidgets('shows the reading layout while loading', (tester) async {
      await pumpAzkarWidget(
        tester,
        const TasbeehReaderSkeleton(fillHeight: 700),
        settle: false,
      );
      await tester.pump();

      expect(
        find.byWidgetPredicate((widget) => widget is Skeletonizer),
        findsOneWidget,
      );
      expect(find.byType(ReadingItemCard), findsOneWidget);
      expect(find.text(AppStrings.addTasbeeh), findsOneWidget);
      expect(find.text(AppStrings.tasbeehListTitle), findsOneWidget);
    });
  });
}

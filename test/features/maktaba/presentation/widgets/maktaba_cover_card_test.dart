import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../views/maktaba_view_harness.dart';

void main() {
  testWidgets('renders the category, title, author and death year', (
    tester,
  ) async {
    final book = testMaktabaBook(
      id: 'b1',
      title: 'المغني',
      author: 'ابن قدامة',
      category: 'fiqh',
      deathYear: 682,
    );
    var taps = 0;

    await pumpMaktabaView(tester, _host(book, () => taps++));

    expect(find.text(AppStrings.maktabaCategoryFiqh), findsOneWidget);
    expect(find.text('المغني'), findsOneWidget);
    expect(find.text('ابن قدامة'), findsOneWidget);
    expect(find.text(AppStrings.maktabaAuthorDeath(682)), findsOneWidget);

    final decoration = _coverDecoration(tester);
    expect(decoration.color, maktabaCoverColor('fiqh'));

    await tester.tap(find.text('المغني'));
    // AppPressable fires the callback after its minimum-visible window.
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('shows the file size when the author has no death year', (
    tester,
  ) async {
    final book = testMaktabaBook(id: 'b2', title: 'رسالة', sizeKb: 2048);

    await pumpMaktabaView(tester, _host(book, () {}));

    expect(find.text(AppStrings.maktabaSizeMb('2.0')), findsOneWidget);
    expect(find.text(AppStrings.maktabaAuthorDeath(0)), findsNothing);
  });

  testWidgets('an unknown category falls back to the turath color', (
    tester,
  ) async {
    final book = testMaktabaBook(id: 'b3', title: 'كتاب', category: 'other');

    await pumpMaktabaView(tester, _host(book, () {}));

    expect(
      _coverDecoration(tester).color,
      AppColorsCommon.maktabaCoverColors['turath'],
    );
  });

  testWidgets('fits a grid cell at text scale 1.5 without overflow', (
    tester,
  ) async {
    final book = testMaktabaBook(
      id: 'b4',
      title: 'كتاب طويل جدا في الفقه الإسلامي والتراث',
      author: 'مؤلف طويل الاسم',
      deathYear: 800,
    );

    await pumpMaktabaView(
      tester,
      _host(book, () {}),
      // Real three-column grid cell on a 400 px phone.
      textScaler: const TextScaler.linear(1.5),
    );

    expect(find.textContaining('كتاب طويل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _host(BookEntity book, VoidCallback onTap) => Scaffold(
  body: Center(
    child: SizedBox(
      width: 117,
      height: 163,
      child: MaktabaCoverCard(book: book, onPressed: onTap),
    ),
  ),
);

BoxDecoration _coverDecoration(WidgetTester tester) {
  final covers = find.descendant(
    of: find.byType(MaktabaCoverCard),
    matching: find.byType(DecoratedBox),
  );
  return tester.widget<DecoratedBox>(covers.first).decoration as BoxDecoration;
}

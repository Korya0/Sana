import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/cards/app_inset_card.dart';

void main() {
  testWidgets('AppInsetCard renders inset border container around child', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            AppSize.init(context);
            return const Scaffold(
              body: AppInsetCard(
                width: double.infinity,
                child: Text('محتوى البطاقة'),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppInsetCard), findsOneWidget);
    expect(find.byType(ClipRRect), findsOneWidget);
    expect(find.text('محتوى البطاقة'), findsOneWidget);
  });
}

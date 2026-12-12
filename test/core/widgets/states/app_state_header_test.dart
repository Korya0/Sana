import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/states/app_state_header.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppStateHeader', () {
    testWidgets('long title and message render in full', (tester) async {
      // test data
      const longTitle =
          'عنوان طويل جدًا يمتد عبر أكثر من سطرين في العرض الضيق ولا ينبغي اقتطاعه أبدًا';
      // test data
      const longMessage =
          'رسالة طويلة جدًا تشرح السبب بالتفصيل الممل وتحتاج إلى أسطر كثيرة لكي تظهر كاملة للمستخدم دون أي اقتطاع أو اختصار قد يخفي معلومة مهمة';

      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          builder: (context, child) {
            AppSize.init(context);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            );
          },
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 200,
                child: Builder(
                  builder: (context) => AppStateHeader(
                    icon: AppIcons.error,
                    iconSize: AppSize.icon48,
                    title: longTitle,
                    message: longMessage,
                    iconBeside: false,
                    titleStyle: AppTextStyles.font20W700Primary(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.error), findsOneWidget);
      expect(find.text(longTitle), findsOneWidget);
      expect(find.text(longMessage), findsOneWidget);
      expect(tester.widget<Text>(find.text(longTitle)).maxLines, isNull);
      expect(tester.widget<Text>(find.text(longMessage)).maxLines, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}

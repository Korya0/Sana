import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_row.dart';

// Pumps one selected row and hands back the colors it rendered under
Future<AppColors> _pumpSelectedRow(
  WidgetTester tester,
  ThemeData theme,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(
        body: Center(
          child: DhikrRepeatSoundRow(
            sound: DhikrRepeatSound.salawatNabi1,
            isSelected: true,
            isPlaying: false,
            onSelected: () {},
            onPreviewToggle: () {},
            onPreviewEnded: () {},
          ),
        ),
      ),
    ),
  );

  final element = tester.element(find.byType(DhikrRepeatSoundRow));
  return Theme.of(element).extension<AppColors>()!;
}

// The disc behind the check on the selected row
Color? _markDiscColor(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .ancestor(
          of: find.byIcon(AppIcons.check),
          matching: find.byType(Container),
        )
        .first,
  );
  return (container.decoration! as BoxDecoration).color;
}

// The disc behind the preview glyph on the selected row
Color? _discColor(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .ancestor(
          of: find.byIcon(AppIcons.play),
          matching: find.byType(Container),
        )
        .first,
  );
  return (container.decoration! as BoxDecoration).color;
}

void main() {
  testWidgets('dark: the selected row keeps its marks readable', (
    tester,
  ) async {
    final colors = await _pumpSelectedRow(tester, AppTheme.dark);

    // The mark is a white disc with the fixed ink check, so it reads on the
    // gold fill
    final mark = tester.widget<Icon>(find.byIcon(AppIcons.check));
    expect(mark.color, AppColorsCommon.black);
    expect(_markDiscColor(tester), AppColorsCommon.white);

    // The label takes the ink colour of a brand surface
    expect(
      tester
          .widget<Text>(
            find.text(AppStrings.dhikrRepeatSoundLabel(1)),
          )
          .style!
          .color,
      colors.textOnPrimary,
    );

    // The preview sits on a white disc, so the glyph is the fixed ink colour
    expect(_discColor(tester), AppColorsCommon.white);
    expect(
      tester.widget<Icon>(find.byIcon(AppIcons.play)).color,
      AppColorsCommon.black,
    );
  });

  testWidgets('light: the selected row keeps its marks readable', (
    tester,
  ) async {
    final colors = await _pumpSelectedRow(tester, AppTheme.light);

    final mark = tester.widget<Icon>(find.byIcon(AppIcons.check));
    expect(mark.color, AppColorsCommon.black);
    expect(_markDiscColor(tester), AppColorsCommon.white);

    expect(
      tester
          .widget<Text>(
            find.text(AppStrings.dhikrRepeatSoundLabel(1)),
          )
          .style!
          .color,
      colors.textOnPrimary,
    );

    expect(_discColor(tester), AppColorsCommon.white);
    expect(
      tester.widget<Icon>(find.byIcon(AppIcons.play)).color,
      AppColorsCommon.black,
    );
  });
}

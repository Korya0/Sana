import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_tile.dart';

Future<void> _pumpTile(
  WidgetTester tester, {
  required DhikrRepeatSound sound,
  bool isSelected = false,
  bool isPlaying = false,
  VoidCallback? onPressed,
  VoidCallback? onPreviewEnded,
  ThemeData? theme,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 100,
            child: DhikrRepeatSoundTile(
              sound: sound,
              isSelected: isSelected,
              isPlaying: isPlaying,
              onPressed: onPressed ?? () {},
              onPreviewEnded: onPreviewEnded ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

// The tile's painted surface
Container _surface(WidgetTester tester) => tester.widget<Container>(
  find
      .descendant(
        of: find.byType(DhikrRepeatSoundTile),
        matching: find.byType(Container),
      )
      .first,
);

void main() {
  testWidgets('names the sound and shows no length', (tester) async {
    await _pumpTile(tester, sound: DhikrRepeatSound.salawatNabi2);

    expect(
      find.text(AppStrings.dhikrRepeatSoundLabel(2)),
      findsOneWidget,
    );
    expect(find.textContaining(' ث'), findsNothing);
  });

  testWidgets('one tap reports the press', (tester) async {
    var presses = 0;
    await _pumpTile(
      tester,
      sound: DhikrRepeatSound.salawatNabi1,
      onPressed: () => presses++,
    );

    await tester.tap(find.byType(DhikrRepeatSoundTile));
    await tester.pump(const Duration(milliseconds: 400));

    expect(presses, 1);
  });

  testWidgets('the chosen tile carries the brand border and a tint', (
    tester,
  ) async {
    await _pumpTile(tester, sound: DhikrRepeatSound.salawatNabi1);

    final resting = _surface(tester).decoration! as BoxDecoration;
    expect(resting.border!.top.color, AppColorsLight.dividerColor);

    await _pumpTile(
      tester,
      sound: DhikrRepeatSound.salawatNabi1,
      isSelected: true,
    );

    final chosen = _surface(tester).decoration! as BoxDecoration;
    expect(chosen.border!.top.color, AppColorsLight.borderBrand);
    expect(chosen.border!.top.width, AppSize.borderWidth * 2);
    expect(chosen.color, isNotNull);
    expect(chosen.color, isNot(AppColorsLight.dividerColor));
  });

  testWidgets('a resting tile shows a speaker, a playing one a ring', (
    tester,
  ) async {
    await _pumpTile(tester, sound: DhikrRepeatSound.salawatNabi1);

    expect(find.byIcon(AppIcons.volume), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await _pumpTile(
      tester,
      sound: DhikrRepeatSound.salawatNabi1,
      isSelected: true,
      isPlaying: true,
    );

    expect(find.byIcon(AppIcons.volume), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('the ring runs for the sound and reports the end', (
    tester,
  ) async {
    var ended = 0;
    await _pumpTile(
      tester,
      sound: DhikrRepeatSound.salawatNabi3,
      isSelected: true,
      isPlaying: true,
      onPreviewEnded: () => ended++,
    );

    // Halfway the ring has advanced but the sound is still running
    await tester.pump(const Duration(milliseconds: 1400));
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, greaterThan(0.2));
    expect(ring.value, lessThan(1));
    expect(ended, 0);

    await tester.pump(const Duration(seconds: 2));
    expect(ended, 1);
  });

  testWidgets('a long label wraps instead of overflowing', (tester) async {
    await _pumpTile(
      tester,
      sound: DhikrRepeatSound.salawatNabi1,
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('the tile exposes its selection and its action', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpTile(
      tester,
      sound: DhikrRepeatSound.salawatNabi2,
      isSelected: true,
    );

    final node = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatSoundLabel(2)),
    );
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
    expect(node.value, AppStrings.dhikrRepeatPreview);
    handle.dispose();
  });
}

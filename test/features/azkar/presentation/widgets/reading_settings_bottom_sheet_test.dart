import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_tasbeeh_settings_section.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_settings_bottom_sheet.dart';

import '../../../../helpers/locale_app_harness.dart';
import 'azkar_widget_test_harness.dart';

void main() {
  group('ReadingSettingsBottomSheet', () {
    testWidgets('renders the title and shared inline settings section', (
      tester,
    ) async {
      await _open(tester);

      expect(find.text(AppStrings.readingSettingsTitle), findsOneWidget);
      expect(find.byType(AzkarTasbeehSettingsSection), findsOneWidget);
      expect(find.text(AppStrings.fontSize), findsOneWidget);
      expect(find.text(AppStrings.hapticFeedback), findsOneWidget);
      expect(find.text(AppStrings.volumeButtonCount), findsOneWidget);
    });

    testWidgets('font size stays inline without navigating to another sheet', (
      tester,
    ) async {
      bool? result;
      await _open(tester, onResult: (value) => result = value);

      await tester.tap(find.text(AppStrings.fontSize));
      await tester.pumpAndSettle();

      expect(find.byType(ReadingSettingsBottomSheet), findsOneWidget);
      expect(result, isNull);
    });

    testWidgets('close icon returns null when the sheet is not nested', (
      tester,
    ) async {
      bool? result;
      await _open(tester, onResult: (value) => result = value);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      expect(result, isNull);
    });

    testWidgets('back icon returns true when the sheet is nested', (
      tester,
    ) async {
      bool? result;
      await _open(tester, isNested: true, onResult: (value) => result = value);

      await tester.tap(find.byIcon(AppIcons.back));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('shows guidance option and invokes callback when tapped', (
      tester,
    ) async {
      var guidanceOpened = false;
      await _open(tester, onOpenGuidance: () => guidanceOpened = true);

      expect(find.text(AppStrings.helpGuide), findsOneWidget);
      await tester.tap(find.text(AppStrings.helpGuide));
      await tester.pumpAndSettle();

      expect(guidanceOpened, isTrue);
    });
  });
}

Future<void> _open(
  WidgetTester tester, {
  bool isNested = false,
  VoidCallback? onOpenGuidance,
  void Function(bool?)? onResult,
}) async {
  final cubit = await createLoadedSettingsCubit();

  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async {
                final result = await showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => BlocProvider<AzkarTasbeehSettingsCubit>.value(
                    value: cubit,
                    child: ReadingSettingsBottomSheet(
                      isNested: isNested,
                      onOpenGuidance: onOpenGuidance,
                    ),
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

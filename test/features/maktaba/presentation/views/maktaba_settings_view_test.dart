import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_cache_size_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_settings_view.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../../../../helpers/scroll_assertions.dart';
import 'maktaba_view_harness.dart';

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..settings = const MaktabaSettingsEntity(useJsDelivr: true)
      ..cacheSize = 4.5;
    sl.registerFactory<MaktabaSettingsCubit>(
      () => MaktabaSettingsCubit(
        GetMaktabaSettingsUseCase(repository),
        UpdateMaktabaSettingsUseCase(repository),
        GetMaktabaCacheSizeUseCase(repository),
        ClearMaktabaCacheUseCase(repository),
      ),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('shows the cache size and the saved toggles', (tester) async {
    await pumpMaktabaView(tester, const MaktabaSettingsView());

    expect(find.text(AppStrings.maktabaCacheSize('4.5')), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(2));
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isFalse);
    expectNoExtraScroll(
      tester,
      reason: 'settings must not scroll when they fit',
    );
  });

  testWidgets('toggling the mirror persists the setting', (tester) async {
    await pumpMaktabaView(tester, const MaktabaSettingsView());

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.settings.useJsDelivr, isFalse);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('clearing the cache asks first and resets the size', (
    tester,
  ) async {
    await pumpMaktabaView(tester, const MaktabaSettingsView());

    await tester.tap(find.text(AppStrings.maktabaClear));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.maktabaClearCacheTitle), findsOneWidget);

    await tester.tap(
      find.widgetWithText(AppPrimaryButton, AppStrings.maktabaClear),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaCacheSize('0.0')), findsOneWidget);
    expect(find.text(AppStrings.maktabaCacheCleared), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a failed toggle shows the save error', (tester) async {
    repository.settingsWriteFails = true;
    await pumpMaktabaView(tester, const MaktabaSettingsView());

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaSettingsSaveError), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isFalse);
    await tester.pump(const Duration(seconds: 3));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';

void main() {
  test('state variants are distinct types', () {
    const states = <QuranState>[
      QuranInitial(),
      QuranLoading(),
      QuranReady(),
      QuranFailed('error'),
    ];

    expect(states.map((state) => state.runtimeType).toSet(), hasLength(4));
  });

  test('QuranFailed keeps its message', () {
    const state = QuranFailed(AppStrings.quranInitError);

    expect(state.message, AppStrings.quranInitError);
  });
}

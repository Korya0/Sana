import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';

InitializeQuranUseCase _useCase({
  Result<void> result = const Success<void>(null),
}) {
  return InitializeQuranUseCase(init: () async {
    if (result is FailureResult<void>) throw StateError('boom');
  });
}

void main() {
  test('initialize emits loading then ready on success', () async {
    final cubit = QuranCubit(initializeQuran: _useCase());
    final states = <QuranState>[];
    cubit.stream.listen(states.add);

    await cubit.initialize();
    await Future<void>.delayed(Duration.zero);

    expect(states, hasLength(2));
    expect(states[0], isA<QuranLoading>());
    expect(states[1], isA<QuranReady>());
    await cubit.close();
  });

  test('initialize emits the friendly failure message', () async {
    final cubit = QuranCubit(
      initializeQuran: _useCase(
        result: const FailureResult<void>(
          GeneralFailure(message: AppStrings.quranInitError),
        ),
      ),
    );
    final states = <QuranState>[];
    cubit.stream.listen(states.add);

    await cubit.initialize();
    await Future<void>.delayed(Duration.zero);

    expect(states.last, isA<QuranFailed>());
    expect((states.last as QuranFailed).message, AppStrings.quranInitError);
    await cubit.close();
  });

  test('retry re-runs initialization', () async {
    var calls = 0;
    final cubit = QuranCubit(
      initializeQuran: InitializeQuranUseCase(
        init: () async {
          calls++;
        },
      ),
    );

    await cubit.initialize();
    await cubit.retry();

    expect(calls, 2);
    expect(cubit.state, isA<QuranReady>());
    await cubit.close();
  });

  test('a closed cubit emits nothing after await', () async {
    var calls = 0;
    final cubit = QuranCubit(
      initializeQuran: InitializeQuranUseCase(
        init: () async {
          calls++;
        },
      ),
    );
    await cubit.close();

    await cubit.initialize();

    expect(calls, 0);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';

InitializeQuranUseCase _useCase({
  void Function()? onInit,
  bool shouldFail = false,
}) {
  return InitializeQuranUseCase(
    init: () async {
      onInit?.call();
      if (shouldFail) throw StateError('boom');
    },
  );
}

Future<List<QuranState>> _states(QuranCubit cubit) async {
  final states = <QuranState>[];
  cubit.stream.listen(states.add);
  return states;
}

void main() {
  group('QuranCubit', () {
    test('initialize emits loading then ready on success', () async {
      final cubit = QuranCubit(initializeQuran: _useCase());
      final states = await _states(cubit);

      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      expect(states, hasLength(2));
      expect(states[0], isA<QuranLoading>());
      expect(states[1], isA<QuranReady>());
      await cubit.close();
    });

    test('initialize emits the friendly failure message', () async {
      final cubit = QuranCubit(initializeQuran: _useCase(shouldFail: true));
      final states = await _states(cubit);

      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      expect(states.last, isA<QuranFailed>());
      expect((states.last as QuranFailed).message, AppStrings.quranInitError);
      await cubit.close();
    });

    test('initialize runs the use case only once', () async {
      var calls = 0;
      final cubit = QuranCubit(
        initializeQuran: _useCase(onInit: () => calls++),
      );

      await cubit.initialize();
      await cubit.initialize();

      expect(calls, 1);
      expect(cubit.state, isA<QuranReady>());
      await cubit.close();
    });

    test('retry re-runs initialization', () async {
      var calls = 0;
      final cubit = QuranCubit(
        initializeQuran: _useCase(onInit: () => calls++),
      );

      await cubit.initialize();
      await cubit.retry();

      expect(calls, 2);
      expect(cubit.state, isA<QuranReady>());
      await cubit.close();
    });

    test('retry after a failure recovers to ready', () async {
      var shouldFail = true;
      final cubit = QuranCubit(
        initializeQuran: InitializeQuranUseCase(
          init: () async {
            if (shouldFail) throw StateError('boom');
          },
        ),
      );
      final states = await _states(cubit);

      await cubit.initialize();
      shouldFail = false;
      await cubit.retry();
      await Future<void>.delayed(Duration.zero);

      expect(states.whereType<QuranFailed>(), hasLength(1));
      expect(states.last, isA<QuranReady>());
      await cubit.close();
    });

    test('a closed cubit emits nothing after await', () async {
      var calls = 0;
      final cubit = QuranCubit(
        initializeQuran: _useCase(onInit: () => calls++),
      );
      await cubit.close();

      await cubit.initialize();

      expect(calls, 0);
    });

    test('starts ready when use case is already initialized', () async {
      final useCase = _useCase();
      await useCase();

      final cubit = QuranCubit(initializeQuran: useCase);

      expect(cubit.state, isA<QuranReady>());
      await cubit.close();
    });
  });
}

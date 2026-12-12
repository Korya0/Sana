import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';

import '../../../../helpers/recording_logger.dart';

void main() {
  group('InitializeQuranUseCase', () {
    test('returns Success when the library initializes', () async {
      var calls = 0;
      final useCase = InitializeQuranUseCase(
        init: () async {
          calls++;
        },
      );

      final result = await useCase();

      expect(result, isA<Success<void>>());
      expect(calls, 1);
      expect(useCase.isInitialized, isTrue);
    });

    test('deduplicates concurrent initialization calls', () async {
      var calls = 0;
      final gate = Completer<void>();
      final useCase = InitializeQuranUseCase(
        init: () async {
          calls++;
          await gate.future;
        },
      );

      final first = useCase();
      final second = useCase();
      gate.complete();
      final results = await Future.wait([first, second]);

      expect(results, everyElement(isA<Success<void>>()));
      expect(calls, 1);
      expect(useCase.isInitialized, isTrue);
    });

    test('returns a friendly failure when initialization throws', () async {
      final logger = RecordingLogger();
      final useCase = InitializeQuranUseCase(
        init: () async => throw StateError('boom'),
        logger: logger,
      );

      final result = await useCase();

      expect(
        result,
        isA<FailureResult<void>>().having(
          (failure) => failure.failure,
          'failure',
          isA<GeneralFailure>().having(
            (general) => general.message,
            'message',
            AppStrings.quranInitError,
          ),
        ),
      );
      expect(logger.errorCount, 1);
    });
  });
}

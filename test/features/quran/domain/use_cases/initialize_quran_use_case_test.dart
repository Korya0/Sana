import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';

void main() {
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
    final useCase = InitializeQuranUseCase(
      init: () async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      },
    );

    final results = await Future.wait([useCase(), useCase()]);

    expect(results, everyElement(isA<Success<void>>()));
    expect(calls, 1);
    expect(useCase.isInitialized, isTrue);
  });

  test('returns a friendly failure when initialization throws', () async {
    final logger = _RecordingLogger();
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
}

class _RecordingLogger extends AppLogger {
  int errorCount = 0;

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    errorCount++;
  }
}

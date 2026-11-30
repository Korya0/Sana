import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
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
  });

  test('returns a friendly failure when initialization throws', () async {
    final useCase = InitializeQuranUseCase(
      init: () async => throw StateError('boom'),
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
  });
}

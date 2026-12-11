import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';

void main() {
  group('Result', () {
    test('success factory carries the data', () {
      const result = Result<int>.success(42);

      expect(result, isA<Success<int>>());
      expect((result as Success<int>).data, 42);
    });

    test('failure factory carries the failure', () {
      const failure = CacheFailure(message: 'cache failed');
      const result = Result<int>.failure(failure);

      expect(result, isA<FailureResult<int>>());
      expect((result as FailureResult<int>).failure, same(failure));
    });

    test('sealed switch is exhaustive over success and failure', () {
      String label(Result<int> result) => switch (result) {
        Success<int>(:final data) => 'success:$data',
        FailureResult<int>(:final failure) => 'failure:${failure.message}',
      };

      expect(label(const Result<int>.success(1)), 'success:1');
      expect(
        label(const Result<int>.failure(CacheFailure(message: 'no cache'))),
        'failure:no cache',
      );
    });
  });
}

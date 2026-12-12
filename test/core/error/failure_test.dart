import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';

void main() {
  group('Failure', () {
    test('carries the resolved message payload', () {
      const failure = GeneralFailure(message: 'something went wrong');

      expect(failure.message, 'something went wrong');
    });

    test('each subtype is a Failure with its own message', () {
      const failures = <Failure>[
        CacheFailure(message: 'cache'),
        NetworkFailure(message: 'network'),
        LocationFailure(message: 'location'),
        SensorFailure(message: 'sensor'),
        PermissionFailure(message: 'permission'),
        GeneralFailure(message: 'general'),
        UnknownFailure(message: 'unknown'),
      ];

      expect(
        failures.map((f) => f.message),
        [
          'cache',
          'network',
          'location',
          'sensor',
          'permission',
          'general',
          'unknown',
        ],
      );
    });

    test('sealed switch is exhaustive over the subtypes', () {
      String label(Failure failure) => switch (failure) {
        CacheFailure() => 'cache',
        NetworkFailure() => 'network',
        LocationFailure() => 'location',
        SensorFailure() => 'sensor',
        PermissionFailure() => 'permission',
        GeneralFailure() => 'general',
        UnknownFailure() => 'unknown',
      };

      expect(label(const CacheFailure(message: 'x')), 'cache');
      expect(label(const NetworkFailure(message: 'x')), 'network');
      expect(label(const LocationFailure(message: 'x')), 'location');
      expect(label(const SensorFailure(message: 'x')), 'sensor');
      expect(label(const PermissionFailure(message: 'x')), 'permission');
      expect(label(const GeneralFailure(message: 'x')), 'general');
      expect(label(const UnknownFailure(message: 'x')), 'unknown');
    });
  });
}

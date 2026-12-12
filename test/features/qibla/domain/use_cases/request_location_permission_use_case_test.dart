import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/use_cases/request_location_permission_use_case.dart';

void main() {
  group('RequestLocationPermissionUseCase', () {
    test('returns granted when permission is granted', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.granted,
      );

      final result = await RequestLocationPermissionUseCase(repository)();

      final success = result as Success<LocationPermissionStatus>;
      expect(success.data, LocationPermissionStatus.granted);
    });

    test('returns denied when permission is denied', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.denied,
      );

      final result = await RequestLocationPermissionUseCase(repository)();

      final success = result as Success<LocationPermissionStatus>;
      expect(success.data, LocationPermissionStatus.denied);
    });

    test(
      'returns permanentlyDenied when permission is permanently denied',
      () async {
        final repository = _FakeRepository(
          status: LocationPermissionStatus.permanentlyDenied,
        );

        final result = await RequestLocationPermissionUseCase(repository)();

        final success = result as Success<LocationPermissionStatus>;
        expect(success.data, LocationPermissionStatus.permanentlyDenied);
      },
    );

    test('passes failure result through unchanged', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.granted,
        failing: true,
      );

      final result = await RequestLocationPermissionUseCase(repository)();

      final failure = result as FailureResult<LocationPermissionStatus>;
      expect(failure.failure, isA<PermissionFailure>());
      expect(failure.failure.message, 'permission request failed');
      expect(repository.callCount, 1);
    });
  });
}

class _FakeRepository implements QiblaRepository {
  _FakeRepository({required this.status, this.failing = false});

  final LocationPermissionStatus status;
  final bool failing;
  int callCount = 0;

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async {
    return const Result.success(
      QiblaEntity(
        direction: 0,
        distanceKm: 0,
        location: QiblaLocation(latitude: 0, longitude: 0),
      ),
    );
  }

  @override
  Future<Result<bool>> hasCompassSensor() async => const Result.success(true);

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async {
    callCount++;
    if (failing) {
      return const Result.failure(
        PermissionFailure(message: 'permission request failed'),
      );
    }
    return Result.success(status);
  }

  @override
  Future<Result<void>> openAppSettings() async => const Result.success(null);

  @override
  Future<Result<void>> openLocationSettings() async =>
      const Result.success(null);

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async =>
      const Result.success(LocationPermissionStatus.granted);

  @override
  Stream<Result<CompassSensorData>> getCompassStream() => const Stream.empty();

  @override
  Stream<Result<QiblaLocation>> getLocationStream() => const Stream.empty();
}

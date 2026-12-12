import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/use_cases/check_location_permission_use_case.dart';

void main() {
  group('CheckLocationPermissionUseCase', () {
    test('delegates and returns granted permission', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.granted,
      );

      final result = await CheckLocationPermissionUseCase(repository)();

      expect(
        (result as Success<LocationPermissionStatus>).data,
        LocationPermissionStatus.granted,
      );
      expect(repository.callCount, 1);
    });

    test('delegates and returns denied permission', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.denied,
      );

      final result = await CheckLocationPermissionUseCase(repository)();

      expect(
        (result as Success<LocationPermissionStatus>).data,
        LocationPermissionStatus.denied,
      );
      expect(repository.callCount, 1);
    });

    test('delegates and returns permanently denied permission', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.permanentlyDenied,
      );

      final result = await CheckLocationPermissionUseCase(repository)();

      expect(
        (result as Success<LocationPermissionStatus>).data,
        LocationPermissionStatus.permanentlyDenied,
      );
      expect(repository.callCount, 1);
    });

    test('passes failure result through', () async {
      final repository = _FakeRepository(
        status: LocationPermissionStatus.granted,
        failing: true,
      );

      final result = await CheckLocationPermissionUseCase(repository)();

      final failure = result as FailureResult<LocationPermissionStatus>;
      expect(failure.failure, isA<PermissionFailure>());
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
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async {
    callCount++;
    if (failing) {
      return const Result.failure(PermissionFailure(message: 'test failure'));
    }
    return Result.success(status);
  }

  @override
  Future<Result<bool>> hasCompassSensor() async => const Result.success(true);

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async =>
      const Result.success(LocationPermissionStatus.granted);

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async =>
      const Result.success(
        QiblaEntity(
          direction: 0,
          distanceKm: 0,
          location: QiblaLocation(latitude: 0, longitude: 0),
        ),
      );

  @override
  Stream<Result<CompassSensorData>> getCompassStream() => const Stream.empty();

  @override
  Stream<Result<QiblaLocation>> getLocationStream() => const Stream.empty();

  @override
  Future<Result<void>> openAppSettings() async => const Result.success(null);

  @override
  Future<Result<void>> openLocationSettings() async =>
      const Result.success(null);
}

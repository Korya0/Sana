import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/use_cases/get_compass_stream_use_case.dart';

void main() {
  group('GetCompassStreamUseCase', () {
    test('delegates and emits compass data', () async {
      final repository = _FakeRepository();

      final result = await GetCompassStreamUseCase(repository)().first;

      final success = result as Success<CompassSensorData>;
      expect(success.data.heading, 33.0);
      expect(success.data.tilt, 4.0);
      expect(repository.callCount, 1);
    });

    test('passes failure results through', () async {
      final repository = _FakeRepository(failing: true);

      final result = await GetCompassStreamUseCase(repository)().first;

      final failure = result as FailureResult<CompassSensorData>;
      expect(failure.failure, isA<SensorFailure>());
      expect(failure.failure.message, 'stream failure');
      expect(repository.callCount, 1);
    });
  });
}

class _FakeRepository implements QiblaRepository {
  _FakeRepository({this.failing = false});

  final bool failing;
  int callCount = 0;

  @override
  Stream<Result<CompassSensorData>> getCompassStream() {
    callCount++;
    if (failing) {
      return Stream.value(
        const Result.failure(SensorFailure(message: 'stream failure')),
      );
    }
    return Stream.value(
      const Result.success(CompassSensorData(heading: 33, tilt: 4)),
    );
  }

  @override
  Future<Result<bool>> hasCompassSensor() async => const Result.success(true);

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async =>
      const Result.success(LocationPermissionStatus.granted);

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
  Stream<Result<QiblaLocation>> getLocationStream() => const Stream.empty();

  @override
  Future<Result<void>> openAppSettings() async => const Result.success(null);

  @override
  Future<Result<void>> openLocationSettings() async =>
      const Result.success(null);
}

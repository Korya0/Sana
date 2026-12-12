import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source_impl.dart';
import 'package:sana/features/qibla/data/models/location_model.dart';

class _FakeLocationService implements LocationService {
  Result<LocationFix> current = Success(
    LocationFix(
      latitude: 30.0444,
      longitude: 31.2357,
      heading: 45,
      takenAt: DateTime.utc(2026, 11, 28),
    ),
  );

  @override
  Future<Result<LocationPermissionStatus>> checkPermission() async =>
      const Success(LocationPermissionStatus.granted);

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() async =>
      const Success(LocationPermissionStatus.granted);

  @override
  Future<Result<LocationFix>> getCurrentLocation() async => current;

  Stream<LocationFix> watchStream = Stream.value(
    LocationFix(
      latitude: 21.4225,
      longitude: 39.8262,
      heading: 90,
      takenAt: DateTime.utc(2026, 11, 28),
    ),
  );

  @override
  Stream<LocationFix> watchLocation() => watchStream;

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);
}

void main() {
  late _FakeLocationService service;
  late LocationLocalDataSourceImpl dataSource;

  group('LocationLocalDataSourceImpl', () {
    setUp(() {
      service = _FakeLocationService();
      dataSource = LocationLocalDataSourceImpl(service);
    });

    test('getCurrentLocation maps shared service result', () async {
      final location = await dataSource.getCurrentLocation();

      expect(location, isA<LocationModel>());
      expect(location.latitude, 30.0444);
      expect(location.longitude, 31.2357);
      expect(location.heading, 45.0);
    });

    test(
      'getCurrentLocation throws LocationFailure when shared service fails',
      () async {
        service.current = const Result.failure(
          LocationFailure(message: AppStrings.locationUnavailableTitle),
        );

        expect(
          dataSource.getCurrentLocation,
          throwsA(
            isA<LocationFailure>().having(
              (failure) => failure.message,
              'message',
              AppStrings.locationUnavailableTitle,
            ),
          ),
        );
      },
    );

    test('onLocationChanged maps streamed results', () async {
      final location = await dataSource.onLocationChanged().first;

      expect(location.latitude, 21.4225);
      expect(location.longitude, 39.8262);
      expect(location.heading, 90.0);
    });

    test(
      'onLocationChanged forwards a Failure from the shared service',
      () async {
        const failure = LocationFailure(message: 'already logged');
        service.watchStream = Stream<LocationFix>.error(failure);

        await expectLater(
          dataSource.onLocationChanged(),
          emitsError(same(failure)),
        );
      },
    );
  });
}

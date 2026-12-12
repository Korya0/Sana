import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/data/constants/qibla_constants.dart';
import 'package:sana/features/qibla/data/data_sources/compass_local_data_source.dart';
import 'package:sana/features/qibla/data/data_sources/location_local_data_source.dart';
import 'package:sana/features/qibla/data/models/location_model.dart';
import 'package:sana/features/qibla/data/repositories/qibla_repository_impl.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

import '../../../../helpers/recording_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  const geolocatorChannel = MethodChannel('flutter.baseflow.com/geolocator');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late _FakeLocationDataSource locationDataSource;
  late _FakeCompassDataSource compassDataSource;
  late RecordingLogger logger;
  late _FakeLocationService locationService;
  late QiblaRepositoryImpl repository;

  group('QiblaRepositoryImpl', () {
    setUp(() {
      locationDataSource = _FakeLocationDataSource(
        location: const LocationModel(
          latitude: 30.0444,
          longitude: 31.2357,
          heading: 45,
        ),
      );
      compassDataSource = _FakeCompassDataSource();
      logger = RecordingLogger();
      locationService = _FakeLocationService();
      repository = QiblaRepositoryImpl(
        locationDataSource,
        compassDataSource,
        logger,
        locationService,
      );
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(permissionChannel, null);
      messenger.setMockMethodCallHandler(geolocatorChannel, null);
    });

    const worldLocations = <_WorldCase>[
      _WorldCase('Cairo', 30.0444, 31.2357, 136.137, 1287.216),
      _WorldCase('London', 51.5074, -0.1278, 118.987, 4793.775),
      _WorldCase('Sydney', -33.8688, 151.2093, 277.5, 13236.255),
      _WorldCase('NewYork', 40.7128, -74.006, 58.482, 10306.306),
      _WorldCase('Equator', 0, 0, 58.508, 4932.87),
      _WorldCase('DateLine', -10, 179.9, 291.532, 15571.495),
    ];

    for (final place in worldLocations) {
      test(
        'calculateQiblaDirection computes bearing at ${place.name}',
        () async {
          locationDataSource.location = LocationModel(
            latitude: place.latitude,
            longitude: place.longitude,
            heading: 45,
          );

          final result = await repository.calculateQiblaDirection();

          final success = result as Success<QiblaEntity>;
          expect(success.data.direction, closeTo(place.bearing, 0.5));
          expect(success.data.distanceKm, closeTo(place.distance, 5));
          expect(success.data.location.latitude, place.latitude);
          expect(success.data.location.longitude, place.longitude);
          expect(success.data.phoneHeading, 45);
          expect(locationDataSource.callCount, 1);
        },
      );
    }

    test('calculateQiblaDirection returns zero distance at Kaaba', () async {
      locationDataSource.location = const LocationModel(
        latitude: 21.4225,
        longitude: 39.8262,
      );

      final result = await repository.calculateQiblaDirection();

      final success = result as Success<QiblaEntity>;
      expect(success.data.distanceKm, closeTo(0, 0.001));
      expect(success.data.direction, closeTo(0, 0.001));
      expect(success.data.phoneHeading, isNull);
    });

    test('calculateQiblaDirection returns LocationFailure on error', () async {
      locationDataSource.error = StateError('gps unavailable');

      final result = await repository.calculateQiblaDirection();

      final failure = result as FailureResult<QiblaEntity>;
      expect(failure.failure, isA<LocationFailure>());
      expect(failure.failure.message, qiblaLocationUnavailableCode);
      expect(logger.errorCount, 1);
    });

    test(
      'calculateQiblaDirection passes an existing Failure without logging',
      () async {
        locationDataSource.error = const LocationFailure(message: 'from below');

        final result = await repository.calculateQiblaDirection();

        final failure = result as FailureResult<QiblaEntity>;
        expect(failure.failure, isA<LocationFailure>());
        expect(failure.failure.message, 'from below');
        expect(logger.errorCount, 0);
      },
    );

    test('hasCompassSensor returns the data source value', () async {
      final result = await repository.hasCompassSensor();

      final success = result as Success<bool>;
      expect(success.data, isTrue);
      expect(compassDataSource.hasSensorCalls, 1);
    });

    test('hasCompassSensor returns SensorFailure on error', () async {
      compassDataSource.error = StateError('sensor missing');

      final result = await repository.hasCompassSensor();

      final failure = result as FailureResult<bool>;
      expect(failure.failure, isA<SensorFailure>());
      expect(failure.failure.message, qiblaCompassUnsupportedCode);
      expect(logger.errorCount, 1);
    });

    test('checkLocationPermission delegates to the shared service', () async {
      locationService.permission = const Success(
        LocationPermissionStatus.denied,
      );

      final result = await repository.checkLocationPermission();

      final success = result as Success<LocationPermissionStatus>;
      expect(success.data, LocationPermissionStatus.denied);
      expect(locationService.checkCalls, 1);
    });

    test(
      'checkLocationPermission passes permanentlyDenied through',
      () async {
        locationService.permission = const Success(
          LocationPermissionStatus.permanentlyDenied,
        );

        final result = await repository.checkLocationPermission();

        final success = result as Success<LocationPermissionStatus>;
        expect(success.data, LocationPermissionStatus.permanentlyDenied);
      },
    );

    test('checkLocationPermission passes through PermissionFailure', () async {
      locationService.permission = const Result.failure(
        PermissionFailure(message: AppStrings.locationPermissionDeniedTitle),
      );

      final result = await repository.checkLocationPermission();

      final failure = result as FailureResult<LocationPermissionStatus>;
      expect(failure.failure, isA<PermissionFailure>());
      expect(failure.failure.message, AppStrings.locationPermissionDeniedTitle);
    });

    test('requestLocationPermission delegates to the shared service', () async {
      locationService.permission = const Success(
        LocationPermissionStatus.granted,
      );

      final result = await repository.requestLocationPermission();

      final success = result as Success<LocationPermissionStatus>;
      expect(success.data, LocationPermissionStatus.granted);
      expect(locationService.requestCalls, 1);
    });

    test(
      'requestLocationPermission passes through PermissionFailure',
      () async {
        locationService.permission = const Result.failure(
          PermissionFailure(message: AppStrings.locationPermissionDeniedTitle),
        );

        final result = await repository.requestLocationPermission();

        final failure = result as FailureResult<LocationPermissionStatus>;
        expect(failure.failure, isA<PermissionFailure>());
      },
    );

    test('getCompassStream passes through sensor data', () async {
      final result = await repository.getCompassStream().first;

      final success = result as Success<CompassSensorData>;
      expect(success.data.heading, 12.0);
      expect(success.data.tilt, 3.0);
      expect(compassDataSource.streamCalls, 1);
    });

    test(
      'getCompassStream converts errors to SensorFailure and logs',
      () async {
        compassDataSource.stream = Stream.error(
          StateError('sensor read failed'),
        );

        final result = await repository.getCompassStream().first;

        final failure = result as FailureResult<CompassSensorData>;
        expect(failure.failure, isA<SensorFailure>());
        expect(failure.failure.message, qiblaCompassUnsupportedCode);
        expect(logger.errorCount, 1);
      },
    );

    test(
      'getCompassStream passes an existing Failure without logging',
      () async {
        compassDataSource.stream = Stream.error(
          const SensorFailure(message: 'from below'),
        );

        final result = await repository.getCompassStream().first;

        final failure = result as FailureResult<CompassSensorData>;
        expect(failure.failure.message, 'from below');
        expect(logger.errorCount, 0);
      },
    );

    test('getLocationStream passes through locations', () async {
      final result = await repository.getLocationStream().first;

      final success = result as Success<LocationModel>;
      expect(success.data.latitude, 30.0444);
      expect(success.data.heading, 45);
      expect(locationDataSource.streamCalls, 1);
    });

    test(
      'getLocationStream converts errors to LocationFailure and logs',
      () async {
        locationDataSource.stream = Stream.error(
          StateError('gps stream failed'),
        );

        final result = await repository.getLocationStream().first;

        final failure = result as FailureResult<QiblaLocation>;
        expect(failure.failure, isA<LocationFailure>());
        expect(failure.failure.message, qiblaLocationUnavailableCode);
        expect(logger.errorCount, 1);
      },
    );

    test(
      'getLocationStream passes an existing Failure without logging',
      () async {
        locationDataSource.stream = Stream<LocationModel>.error(
          const LocationFailure(message: 'from below'),
        );

        final result = await repository.getLocationStream().first;

        final failure = result as FailureResult<QiblaLocation>;
        expect(failure.failure.message, 'from below');
        expect(logger.errorCount, 0);
      },
    );

    test('openAppSettings delegates to the shared service', () async {
      locationService.settingsResult = const Success<void>(null);

      final result = await repository.openAppSettings();

      expect(result, isA<Success<void>>());
      expect(locationService.appSettingsCalls, 1);
    });

    test('openAppSettings passes through GeneralFailure', () async {
      locationService.settingsResult = const Result.failure(
        GeneralFailure(message: AppStrings.locationPermissionDeniedTitle),
      );

      final result = await repository.openAppSettings();

      final failure = result as FailureResult<void>;
      expect(failure.failure, isA<GeneralFailure>());
      expect(failure.failure.message, AppStrings.locationPermissionDeniedTitle);
    });

    test('openLocationSettings delegates to the shared service', () async {
      locationService.settingsResult = const Success<void>(null);

      final result = await repository.openLocationSettings();

      expect(result, isA<Success<void>>());
      expect(locationService.locationSettingsCalls, 1);
    });

    test('openLocationSettings passes through GeneralFailure', () async {
      locationService.settingsResult = const Result.failure(
        GeneralFailure(message: AppStrings.locationUnavailableTitle),
      );

      final result = await repository.openLocationSettings();

      final failure = result as FailureResult<void>;
      expect(failure.failure, isA<GeneralFailure>());
      expect(failure.failure.message, AppStrings.locationUnavailableTitle);
    });
  });
}

class _FakeLocationService implements LocationService {
  Result<LocationPermissionStatus> permission = const Success(
    LocationPermissionStatus.granted,
  );
  Result<void> settingsResult = const Success<void>(null);
  int checkCalls = 0;
  int requestCalls = 0;
  int appSettingsCalls = 0;
  int locationSettingsCalls = 0;

  @override
  Future<Result<LocationPermissionStatus>> checkPermission() async {
    checkCalls++;
    return permission;
  }

  @override
  Future<Result<LocationPermissionStatus>> requestPermission() async {
    requestCalls++;
    return permission;
  }

  @override
  Future<Result<LocationFix>> getCurrentLocation() async =>
      const Result.failure(
        LocationFailure(message: AppStrings.locationUnavailableTitle),
      );

  @override
  Stream<LocationFix> watchLocation() => const Stream.empty();

  @override
  Future<Result<void>> openAppSettings() async {
    appSettingsCalls++;
    return settingsResult;
  }

  @override
  Future<Result<void>> openLocationSettings() async {
    locationSettingsCalls++;
    return settingsResult;
  }
}

class _WorldCase {
  const _WorldCase(
    this.name,
    this.latitude,
    this.longitude,
    this.bearing,
    this.distance,
  );

  final String name;
  final double latitude;
  final double longitude;
  final double bearing;
  final double distance;
}

class _FakeLocationDataSource implements LocationLocalDataSource {
  _FakeLocationDataSource({required this.location});

  LocationModel location;
  Object? error;
  Stream<LocationModel>? stream;
  int callCount = 0;
  int streamCalls = 0;

  @override
  Future<LocationModel> getCurrentLocation() async {
    callCount++;
    if (error != null) throw error!;
    return location;
  }

  @override
  Stream<LocationModel> onLocationChanged() {
    streamCalls++;
    return stream ?? Stream.value(location);
  }
}

class _FakeCompassDataSource implements CompassLocalDataSource {
  bool hasSensor = true;
  Object? error;
  Stream<CompassSensorData>? stream;
  int hasSensorCalls = 0;
  int streamCalls = 0;

  @override
  Future<bool> hasCompassSensor() async {
    hasSensorCalls++;
    if (error != null) throw error!;
    return hasSensor;
  }

  @override
  Stream<CompassSensorData> onCompassChanged() {
    streamCalls++;
    return stream ??
        Stream.value(
          const CompassSensorData(heading: 12, tilt: 3),
        );
  }
}

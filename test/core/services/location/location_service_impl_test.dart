import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/location/location_service_impl.dart';

import '../../../helpers/recording_logger.dart';

class _FakePlatform implements LocationPlatform {
  LocationPermissionStatus permission = LocationPermissionStatus.granted;
  LocationPermissionStatus requestResult = LocationPermissionStatus.granted;
  LocationFix fix = LocationFix(
    latitude: 21.4225,
    longitude: 39.8262,
    takenAt: DateTime.utc(2026, 11, 28),
  );
  Stream<LocationFix> positionStream = const Stream<LocationFix>.empty();
  Stream<LocationFix> Function()? positionStreamFactory;

  Object? hasPermissionError;
  Object? requestPermissionError;
  Object? getCurrentPositionError;
  Object? openAppSettingsError;
  Object? openLocationSettingsError;

  bool openAppSettingsResult = true;
  bool openLocationSettingsResult = true;

  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;
  int getCurrentPositionCalls = 0;
  int watchPositionCalls = 0;

  @override
  Future<LocationPermissionStatus> hasPermission() async {
    if (hasPermissionError != null) throw hasPermissionError!;
    return permission;
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    if (requestPermissionError != null) throw requestPermissionError!;
    return requestResult;
  }

  @override
  Future<LocationFix> getCurrentPosition() async {
    getCurrentPositionCalls++;
    if (getCurrentPositionError != null) throw getCurrentPositionError!;
    return fix;
  }

  @override
  Stream<LocationFix> watchPosition() {
    watchPositionCalls++;
    return positionStreamFactory?.call() ?? positionStream;
  }

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCalls++;
    if (openAppSettingsError != null) throw openAppSettingsError!;
    return openAppSettingsResult;
  }

  @override
  Future<bool> openLocationSettings() async {
    openLocationSettingsCalls++;
    if (openLocationSettingsError != null) throw openLocationSettingsError!;
    return openLocationSettingsResult;
  }
}

void main() {
  group('LocationServiceImpl', () {
    late _FakePlatform platform;
    late RecordingLogger logger;
    late LocationServiceImpl service;

    setUp(() {
      platform = _FakePlatform();
      logger = RecordingLogger();
      service = LocationServiceImpl(logger: logger, platform: platform);
    });

    test('checkPermission returns the platform permission status', () async {
      platform.permission = LocationPermissionStatus.denied;

      final result = await service.checkPermission();

      expect(result, isA<Success<LocationPermissionStatus>>());
      expect(
        (result as Success<LocationPermissionStatus>).data,
        LocationPermissionStatus.denied,
      );
    });

    test(
      'checkPermission passes permanentlyDenied through from the platform',
      () async {
        platform.permission = LocationPermissionStatus.permanentlyDenied;

        final result = await service.checkPermission();

        expect(result, isA<Success<LocationPermissionStatus>>());
        expect(
          (result as Success<LocationPermissionStatus>).data,
          LocationPermissionStatus.permanentlyDenied,
        );
      },
    );

    test(
      'checkPermission returns PermissionFailure and logs once when the platform throws',
      () async {
        final error = Exception('plugin missing');
        platform.hasPermissionError = error;

        final result = await service.checkPermission();

        expect(result, isA<FailureResult<LocationPermissionStatus>>());
        expect(
          (result as FailureResult<LocationPermissionStatus>).failure,
          isA<PermissionFailure>(),
        );
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'LocationService: checkPermission failed',
        );
        expect(logger.entries.single.error, same(error));
        expect(logger.entries.single.stackTrace, isNotNull);
      },
    );

    test('requestPermission returns the platform answer', () async {
      platform.requestResult = LocationPermissionStatus.permanentlyDenied;

      final result = await service.requestPermission();

      expect(result, isA<Success<LocationPermissionStatus>>());
      expect(
        (result as Success<LocationPermissionStatus>).data,
        LocationPermissionStatus.permanentlyDenied,
      );
    });

    test(
      'requestPermission returns PermissionFailure and logs once when the platform throws',
      () async {
        final error = Exception('request failed');
        platform.requestPermissionError = error;

        final result = await service.requestPermission();

        expect(result, isA<FailureResult<LocationPermissionStatus>>());
        expect(
          (result as FailureResult<LocationPermissionStatus>).failure,
          isA<PermissionFailure>(),
        );
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'LocationService: requestPermission failed',
        );
        expect(logger.entries.single.error, same(error));
      },
    );

    test('getCurrentLocation returns the platform fix', () async {
      final result = await service.getCurrentLocation();

      expect(result, isA<Success<LocationFix>>());
      expect((result as Success<LocationFix>).data, same(platform.fix));
      expect(platform.getCurrentPositionCalls, 1);
    });

    test(
      'getCurrentLocation returns PermissionFailure when permission is denied',
      () async {
        platform.permission = LocationPermissionStatus.denied;

        final result = await service.getCurrentLocation();

        expect(result, isA<FailureResult<LocationFix>>());
        expect(
          (result as FailureResult<LocationFix>).failure,
          isA<PermissionFailure>().having(
            (failure) => failure.message,
            'message',
            AppStrings.locationPermissionDeniedTitle,
          ),
        );
        expect(platform.getCurrentPositionCalls, 0);
        expect(logger.entries, isEmpty);
      },
    );

    test(
      'getCurrentLocation returns PermissionFailure when permanently denied',
      () async {
        platform.permission = LocationPermissionStatus.permanentlyDenied;

        final result = await service.getCurrentLocation();

        expect(result, isA<FailureResult<LocationFix>>());
        expect(
          (result as FailureResult<LocationFix>).failure,
          isA<PermissionFailure>(),
        );
        expect(platform.getCurrentPositionCalls, 0);
        expect(logger.entries, isEmpty);
      },
    );

    test(
      'getCurrentLocation returns LocationFailure and logs once when the platform throws',
      () async {
        final error = Exception('no fix');
        platform.getCurrentPositionError = error;

        final result = await service.getCurrentLocation();

        expect(result, isA<FailureResult<LocationFix>>());
        expect(
          (result as FailureResult<LocationFix>).failure,
          isA<LocationFailure>(),
        );
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'LocationService: getCurrentLocation failed',
        );
        expect(logger.entries.single.error, same(error));
      },
    );

    test(
      'getCurrentLocation passes an existing Failure through without logging',
      () async {
        const failure = LocationFailure(message: 'from below');
        platform.getCurrentPositionError = failure;

        final result = await service.getCurrentLocation();

        expect(result, isA<FailureResult<LocationFix>>());
        expect((result as FailureResult<LocationFix>).failure, same(failure));
        expect(logger.entries, isEmpty);
      },
    );

    test('watchLocation forwards fixes from the platform stream', () async {
      final fix = LocationFix(
        latitude: 24.7136,
        longitude: 46.6753,
        heading: 90,
        takenAt: DateTime.utc(2026, 12, 7),
      );
      platform.positionStream = Stream.value(fix);

      await expectLater(service.watchLocation(), emits(same(fix)));
      expect(platform.watchPositionCalls, 1);
    });

    test(
      'watchLocation reconnects after a transient error and delivers the fix',
      () async {
        final error = Exception('stream failed');
        final fix = LocationFix(
          latitude: 24.7136,
          longitude: 46.6753,
          heading: 90,
          takenAt: DateTime.utc(2026, 12, 7),
        );
        platform.positionStreamFactory = () => platform.watchPositionCalls == 1
            ? Stream<LocationFix>.error(error)
            : Stream<LocationFix>.value(fix);

        await expectLater(service.watchLocation(), emits(same(fix)));

        expect(platform.watchPositionCalls, 2);
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'LocationService: watchLocation failed',
        );
        expect(logger.entries.single.error, same(error));
        expect(logger.entries.single.stackTrace, isNotNull);
      },
    );

    test(
      'watchLocation emits one LocationFailure after exhausting reconnects',
      () async {
        final error = Exception('stream failed');
        platform.positionStreamFactory = () => Stream<LocationFix>.error(error);

        await expectLater(
          service.watchLocation(),
          emitsError(
            isA<LocationFailure>().having(
              (failure) => failure.message,
              'message',
              AppStrings.locationUnavailableTitle,
            ),
          ),
        );

        // Initial subscription plus three reconnect attempts, each logged.
        expect(platform.watchPositionCalls, 4);
        expect(logger.entries, hasLength(4));
        for (final entry in logger.entries) {
          expect(entry.message, 'LocationService: watchLocation failed');
          expect(entry.error, same(error));
          expect(entry.stackTrace, isNotNull);
        }
      },
    );

    test(
      'watchLocation passes an existing Failure through without logging',
      () async {
        const failure = LocationFailure(message: 'from below');
        platform.positionStream = Stream.error(failure);

        await expectLater(service.watchLocation(), emitsError(same(failure)));
        expect(logger.entries, isEmpty);
        expect(platform.watchPositionCalls, 1);
      },
    );

    test(
      'openAppSettings returns success after opening the settings',
      () async {
        final result = await service.openAppSettings();

        expect(result, isA<Success<void>>());
        expect(platform.openAppSettingsCalls, 1);
      },
    );

    test(
      'openAppSettings returns GeneralFailure when the settings cannot be opened',
      () async {
        platform.openAppSettingsResult = false;

        final result = await service.openAppSettings();

        expect(result, isA<FailureResult<void>>());
        expect(
          (result as FailureResult<void>).failure,
          isA<GeneralFailure>(),
        );
        expect(platform.openAppSettingsCalls, 1);
        expect(logger.entries, isEmpty);
      },
    );

    test(
      'openAppSettings returns GeneralFailure and logs once when the platform throws',
      () async {
        final error = Exception('settings failed');
        platform.openAppSettingsError = error;

        final result = await service.openAppSettings();

        expect(result, isA<FailureResult<void>>());
        expect(
          (result as FailureResult<void>).failure,
          isA<GeneralFailure>().having(
            (failure) => failure.message,
            'message',
            AppStrings.locationSettingsError,
          ),
        );
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'LocationService: openAppSettings failed',
        );
        expect(logger.entries.single.error, same(error));
      },
    );

    test(
      'openLocationSettings returns success after opening the settings',
      () async {
        final result = await service.openLocationSettings();

        expect(result, isA<Success<void>>());
        expect(platform.openLocationSettingsCalls, 1);
      },
    );

    test(
      'openLocationSettings returns GeneralFailure when the settings cannot be opened',
      () async {
        platform.openLocationSettingsResult = false;

        final result = await service.openLocationSettings();

        expect(result, isA<FailureResult<void>>());
        expect(
          (result as FailureResult<void>).failure,
          isA<GeneralFailure>(),
        );
        expect(platform.openLocationSettingsCalls, 1);
      },
    );

    test(
      'openLocationSettings returns GeneralFailure and logs once when the platform throws',
      () async {
        final error = Exception('settings failed');
        platform.openLocationSettingsError = error;

        final result = await service.openLocationSettings();

        expect(result, isA<FailureResult<void>>());
        expect(
          (result as FailureResult<void>).failure,
          isA<GeneralFailure>().having(
            (failure) => failure.message,
            'message',
            AppStrings.locationSettingsError,
          ),
        );
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'LocationService: openLocationSettings failed',
        );
        expect(logger.entries.single.error, same(error));
      },
    );
  });
}

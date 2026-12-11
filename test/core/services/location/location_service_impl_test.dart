import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service_impl.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/utils/app_logger.dart';

class _FakePlatform implements LocationPlatform {
  bool permission = true;
  bool requestResult = true;
  LocationFix fix = LocationFix(
    latitude: 21.4225,
    longitude: 39.8262,
    takenAt: DateTime.utc(2026, 11, 28),
  );
  Stream<LocationFix> positionStream = const Stream<LocationFix>.empty();

  Object? hasPermissionError;
  Object? requestPermissionError;
  Object? getCurrentPositionError;
  Object? openAppSettingsError;
  Object? openLocationSettingsError;

  bool openAppSettingsResult = true;
  bool openLocationSettingsResult = true;

  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;

  @override
  Future<bool> hasPermission() async {
    if (hasPermissionError != null) throw hasPermissionError!;
    return permission;
  }

  @override
  Future<bool> requestPermission() async {
    if (requestPermissionError != null) throw requestPermissionError!;
    return requestResult;
  }

  @override
  Future<LocationFix> getCurrentPosition() async {
    if (getCurrentPositionError != null) throw getCurrentPositionError!;
    return fix;
  }

  @override
  Stream<LocationFix> watchPosition() => positionStream;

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

class _LogEntry {
  const _LogEntry(this.message, this.error, this.stackTrace);

  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}

class _RecordingLogger extends AppLogger {
  final List<_LogEntry> entries = [];

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    entries.add(_LogEntry(message, error, stackTrace));
  }
}

void main() {
  group('LocationServiceImpl', () {
    late _FakePlatform platform;
    late _RecordingLogger logger;
    late LocationServiceImpl service;

    setUp(() {
      platform = _FakePlatform();
      logger = _RecordingLogger();
      service = LocationServiceImpl(logger: logger, platform: platform);
    });

    test('checkPermission returns the platform permission status', () async {
      platform.permission = false;

      final result = await service.checkPermission();

      expect(result, isA<Success<bool>>());
      expect((result as Success<bool>).data, isFalse);
    });

    test(
      'checkPermission returns PermissionFailure and logs once when the platform throws',
      () async {
        final error = Exception('plugin missing');
        platform.hasPermissionError = error;

        final result = await service.checkPermission();

        expect(result, isA<FailureResult<bool>>());
        expect(
          (result as FailureResult<bool>).failure,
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
      platform.requestResult = false;

      final result = await service.requestPermission();

      expect(result, isA<Success<bool>>());
      expect((result as Success<bool>).data, isFalse);
    });

    test(
      'requestPermission returns PermissionFailure and logs once when the platform throws',
      () async {
        final error = Exception('request failed');
        platform.requestPermissionError = error;

        final result = await service.requestPermission();

        expect(result, isA<FailureResult<bool>>());
        expect(
          (result as FailureResult<bool>).failure,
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
    });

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
    });

    test(
      'watchLocation converts platform stream errors to LocationFailure and logs once',
      () async {
        final error = Exception('stream failed');
        platform.positionStream = Stream.error(error);

        await expectLater(
          service.watchLocation(),
          emitsError(isA<LocationFailure>()),
        );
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
      'watchLocation passes an existing Failure through without logging',
      () async {
        const failure = LocationFailure(message: 'from below');
        platform.positionStream = Stream.error(failure);

        await expectLater(service.watchLocation(), emitsError(same(failure)));
        expect(logger.entries, isEmpty);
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
          isA<GeneralFailure>(),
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
          isA<GeneralFailure>(),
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

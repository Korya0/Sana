import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/app_icon/app_icon_service_impl.dart';
import 'package:sana/core/utils/app_logger.dart';

void main() {
  test('applies the requested variant through the platform', () async {
    final platform = _FakePlatform();
    final service = AppIconServiceImpl(
      platform: platform,
      logger: _RecordingLogger(),
    );

    final result = await service.apply(AppIconVariant.dark);

    expect(result, isA<Success<void>>());
    expect(platform.applied, [AppIconVariant.dark]);
  });

  test('reports a platform failure once and keeps the app running', () async {
    final platform = _FakePlatform(failure: PlatformException(code: 'failed'));
    final logger = _RecordingLogger();
    final service = AppIconServiceImpl(platform: platform, logger: logger);

    final result = await service.apply(AppIconVariant.light);

    expect(result, isA<FailureResult<void>>());
    expect((result as FailureResult<void>).failure, isA<GeneralFailure>());
    expect(platform.applied, isEmpty);
    expect(logger.errors, ['AppIconService: switch variant failed']);
  });

  test('maps an unexpected platform error to an unknown failure', () async {
    final platform = _FakePlatform(failure: StateError('bad payload'));
    final logger = _RecordingLogger();
    final service = AppIconServiceImpl(platform: platform, logger: logger);

    final result = await service.apply(AppIconVariant.dark);

    expect(result, isA<FailureResult<void>>());
    expect((result as FailureResult<void>).failure, isA<UnknownFailure>());
    expect(logger.errors, hasLength(1));
  });

  test('does nothing when the platform cannot switch icons', () async {
    final platform = _FakePlatform(isSupported: false);
    final service = AppIconServiceImpl(
      platform: platform,
      logger: _RecordingLogger(),
    );

    final result = await service.apply(AppIconVariant.light);

    expect(result, isA<Success<void>>());
    expect(platform.applied, isEmpty);
  });

  test('treats a missing native bridge as no work to do', () async {
    final platform = _FakePlatform(failure: MissingPluginException());
    final logger = _RecordingLogger();
    final service = AppIconServiceImpl(platform: platform, logger: logger);

    final result = await service.apply(AppIconVariant.light);

    expect(result, isA<Success<void>>());
    expect(logger.errors, isEmpty);
    expect(logger.warnings, ['AppIconService: native bridge unavailable']);
  });

  test('skips a second switch while the first one is running', () async {
    final platform = _FakePlatform(completer: Completer<void>());
    final service = AppIconServiceImpl(
      platform: platform,
      logger: _RecordingLogger(),
    );

    final first = service.apply(AppIconVariant.dark);
    final second = await service.apply(AppIconVariant.light);

    expect(second, isA<Success<void>>());
    expect(platform.applied, [AppIconVariant.dark]);

    platform.completer!.complete();
    await first;
  });

  test('runs again after a switch finished', () async {
    final platform = _FakePlatform();
    final service = AppIconServiceImpl(
      platform: platform,
      logger: _RecordingLogger(),
    );

    await service.apply(AppIconVariant.dark);
    await service.apply(AppIconVariant.light);

    expect(platform.applied, [AppIconVariant.dark, AppIconVariant.light]);
  });
}

class _FakePlatform implements AppIconPlatform {
  _FakePlatform({this.isSupported = true, this.failure, this.completer});

  @override
  final bool isSupported;

  final Object? failure;
  final Completer<void>? completer;
  final List<AppIconVariant> applied = [];

  @override
  Future<void> setVariant(AppIconVariant variant) async {
    if (failure != null) throw failure!;
    applied.add(variant);
    await completer?.future;
  }
}

class _RecordingLogger extends AppLogger {
  final List<String> errors = [];
  final List<String> warnings = [];

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    errors.add(message);
  }

  @override
  void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    warnings.add(message);
  }
}

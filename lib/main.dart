import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sana/core/di/app_initializer.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/sana_app.dart';
import 'package:sana/startup_failure_app.dart';

// Temporary experiment: always show the startup failure screen.
bool _forceStartupFailureForExperiment = true;

// App entry
Future<void> main() async {
  // Unexpected errors, installed before initialization so startup errors are
  // reported too. The logger only exists after the DI container is populated.
  FlutterError.onError = (details) {
    if (sl.isRegistered<AppLogger>()) {
      sl<AppLogger>().error(
        'FlutterError: uncaught exception',
        error: details.exception,
        stackTrace: details.stack,
      );
    } else {
      FlutterError.presentError(details);
    }
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    if (sl.isRegistered<AppLogger>()) {
      sl<AppLogger>().error(
        'PlatformDispatcher: uncaught error',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
    return false;
  };

  final initialized = await _tryInitialize();

  if (_forceStartupFailureForExperiment || !initialized) {
    runApp(
      const StartupFailureApp(onRetry: _tryInitialize, onInitialized: _runApp),
    );
    return;
  }

  _runApp();
}

Future<bool> _tryInitialize() async {
  try {
    // A retry after a partial initialization must not re-register services.
    if (sl.isRegistered<AppLogger>()) {
      await sl.reset();
    }
    await AppInitializer.initialize();
    return true;
  } on Object catch (error, stackTrace) {
    const AppLogger().error(
      'AppInitializer: initialize failed',
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  }
}

void _runApp() {
  final iconService = sl<AppIconService>();

  runApp(
    // Debug preview
    kDebugMode && kIsWeb
        ? DevicePreview(builder: (context) => SanaApp(iconService: iconService))
        // Release
        : SanaApp(iconService: iconService),
  );
}

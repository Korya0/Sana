import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sana/core/di/app_initializer.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/sana_app.dart';

// App entry
void main() async {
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

  await AppInitializer.initialize();

  runApp(
    // Debug preview
    kDebugMode && kIsWeb
        ? DevicePreview(builder: (context) => const SanaApp())
        // Release
        : const SanaApp(),
  );
}

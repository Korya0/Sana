import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sana/core/di/app_initializer.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/sana_app.dart';

// App entry
void main() async {
  await AppInitializer.initialize();

  // Unexpected errors
  FlutterError.onError = (details) => sl<AppLogger>().error(
    'FlutterError: uncaught exception',
    error: details.exception,
    stackTrace: details.stack,
  );
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    sl<AppLogger>().error(
      'PlatformDispatcher: uncaught error',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };

  runApp(
    // Debug preview
    kDebugMode && kIsWeb
        ? DevicePreview(builder: (context) => const SanaApp())
        // Release
        : const SanaApp(),
  );
}

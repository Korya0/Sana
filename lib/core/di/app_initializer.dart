import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/features/azkar/di/azkar_di.dart';
import 'package:sana/features/salawat_repeat/di/salawat_repeat_di.dart';
import 'package:sana/features/qibla/di/qibla_di.dart';
import 'package:sana/features/quran/di/quran_di.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/utils/app_bloc_observer.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';

final class AppInitializer {
  AppInitializer._();

  static const AppLogger _logger = AppLogger();

  /// Initializes the app.
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Silence noisy third-party GetX logs (used internally by quran_library).
    Get.isLogEnable = false;

    // Observe all Cubits/Blocs from startup.
    Bloc.observer = const AppBlocObserver();

    _logger.app('Initializing...');

    // System bar color
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // Portrait only
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Dependency injection
    await setupCoreDependencies(sl);
    await sl<NotificationService>().initialize();
    await sl<NotificationService>().rescheduleAll(now: DateTime.now());
    setupAzkarDependencies(sl);
    setupQiblaDependencies(sl);
    setupQuranDependencies(sl);
    setupSalawatRepeatDependencies(sl);
    await sl<InitializeQuranUseCase>()();

    // Notification opened while the app was not running
    NotificationNavigation.consumePending();

    _logger.app('Ready');
  }
}

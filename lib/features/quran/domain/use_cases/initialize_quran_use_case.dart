import 'package:quran_library/quran_library.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';

class InitializeQuranUseCase {
  InitializeQuranUseCase({
    Future<void> Function()? init,
    AppLogger logger = const AppLogger(),
  }) : _init = init ?? QuranLibrary.init,
       _logger = logger;

  final Future<void> Function() _init;
  final AppLogger _logger;
  bool _isInitialized = false;
  Future<Result<void>>? _inFlight;

  bool get isInitialized => _isInitialized;

  // Initialize once
  Future<Result<void>> call() => _inFlight ??= _run();

  Future<Result<void>> _run() async {
    try {
      await _init();
      _isInitialized = true;
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'InitializeQuranUseCase: initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(
        GeneralFailure(message: AppStrings.quranInitError),
      );
    } finally {
      _inFlight = null;
    }
  }
}

import 'package:flutter/services.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';

class ClipboardService {
  const ClipboardService({AppLogger logger = const AppLogger()})
    : _logger = logger;

  final AppLogger _logger;

  // Copies text to clipboard
  Future<Result<void>> copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'ClipboardService: copy failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        UnknownFailure(message: AppStrings.clipboardCopyError),
      );
    }
  }
}

import 'package:quran_library/quran_library.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';

class InitializeQuranUseCase {
  InitializeQuranUseCase({Future<void> Function()? init})
    : _init = init ?? QuranLibrary.init;

  final Future<void> Function() _init;

  // Initialize once
  Future<Result<void>> call() async {
    try {
      await _init();
      return const Success<void>(null);
    } catch (_) {
      return const FailureResult<void>(
        GeneralFailure(message: AppStrings.quranInitError),
      );
    }
  }
}

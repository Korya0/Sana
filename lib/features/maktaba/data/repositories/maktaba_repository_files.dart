import 'package:dio/dio.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';

/// Fetches remote texts. The library is online-only: nothing is stored on the
/// device, so every open reads the network and a missing connection surfaces
/// as an offline state with a retry.
mixin MaktabaRepositoryFilesMixin {
  AppLogger get logger;
  MaktabaRemoteDataSource get remoteDataSource;
  MaktabaSettingsDataSource get settingsDataSource;

  // Downloads one text through the configured host
  Future<String> fetchText(String url, {CancelToken? cancelToken}) =>
      remoteDataSource.fetchText(
        url,
        useJsDelivr: settingsDataSource.read().useJsDelivr,
        cancelToken: cancelToken,
      );

  // Converts a fetch failure into a user-facing failure
  Result<T> fetchFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    logger.error(message, error: error, stackTrace: stackTrace);
    if (error is MaktabaFetchException) {
      return const Result.failure(
        NetworkFailure(message: AppStrings.maktabaOffline),
      );
    }
    return const Result.failure(
      NetworkFailure(message: AppStrings.maktabaLoadError),
    );
  }
}

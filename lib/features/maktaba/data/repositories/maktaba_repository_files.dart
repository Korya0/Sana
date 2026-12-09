import 'dart:convert';
import 'dart:typed_data';

import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';

mixin MaktabaRepositoryFilesMixin {
  AppLogger get logger;
  MaktabaCacheDataSource get cacheDataSource;
  MaktabaRemoteDataSource get remoteDataSource;
  MaktabaSettingsDataSource get settingsDataSource;

  // Downloads files in small batches so a whole tafsir stays reasonably quick
  Future<void> downloadAll(Iterable<String> urls) async {
    // Files are fetched one part at a time: a large text is split into byte
    // ranges, and a collection of files (hadith sections, tafsir surahs) is
    // saved sequentially instead of filling the network with every request.
    for (final url in urls) {
      final cached = await cacheDataSource.readText(url);
      if (cached != null) continue;
      await downloadInParts(url);
    }
  }

  Future<void> downloadInParts(String url) async {
    final useJsDelivr = settingsDataSource.read().useJsDelivr;
    final bytes = BytesBuilder(copy: false);
    var start = 0;
    while (true) {
      final chunk = await remoteDataSource.fetchChunk(
        url,
        start: start,
        end: start + MaktabaConstants.downloadChunkBytes - 1,
        useJsDelivr: useJsDelivr,
      );
      bytes.add(chunk.bytes);
      // A mirror may ignore Range and return the whole file at once; stop as
      // soon as the last byte arrived (or the server sent nothing usable).
      if (!chunk.partial || chunk.bytes.isEmpty) break;
      final total = chunk.totalBytes;
      if (total != null && start + chunk.bytes.length >= total) break;
      start += chunk.bytes.length;
    }
    await cacheDataSource.writeText(url, utf8.decode(bytes.takeBytes()));
  }

  // Reads from the device cache, otherwise downloads the text; only an
  // explicit download stores it on the device (persist: true)
  Future<String> loadText(String url, {required bool persist}) async {
    final cached = await cacheDataSource.readText(url);
    if (cached != null) return cached;
    final settings = settingsDataSource.read();
    final text = await remoteDataSource.fetchText(
      url,
      useJsDelivr: settings.useJsDelivr,
    );
    if (persist) await cacheDataSource.writeText(url, text);
    return text;
  }

  // Converts a download failure into a user-facing failure
  Result<T> downloadFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    logger.error(message, error: error, stackTrace: stackTrace);
    if (error is MaktabaDownloadException) {
      return const Result.failure(
        NetworkFailure(message: AppStrings.maktabaDownloadError),
      );
    }
    return const Result.failure(
      CacheFailure(message: AppStrings.maktabaDownloadError),
    );
  }
}

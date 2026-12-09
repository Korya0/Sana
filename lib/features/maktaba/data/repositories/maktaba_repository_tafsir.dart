import 'package:flutter/foundation.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_parsers.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

mixin MaktabaRepositoryTafsirMixin {
  Map<String, Map<int, String>> get tafsirCache;
  Future<List<List<PassageEntity>>>? get quranFuture;
  set quranFuture(Future<List<List<PassageEntity>>>? value);
  List<List<PassageEntity>>? get quranSnapshot;
  set quranSnapshot(List<List<PassageEntity>>? value);

  // Implemented by the files mixin.
  Future<String> loadText(String url, {required bool persist});
  Result<T> downloadFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  );

  // Downloads and parses one tafsir surah
  Future<Result<Map<int, String>>> getTafsirSurah(
    String slug,
    int surah,
  ) async {
    final cacheKey = '$slug/$surah';
    try {
      final cached = tafsirCache[cacheKey];
      if (cached != null) return Result.success(cached);

      final text = await loadText(
        MaktabaConstants.tafsirUrl(slug, surah),
        persist: false,
      );
      final tafsir = parseMaktabaTafsirSurah(text);
      tafsirCache[cacheKey] = tafsir;
      return Result.success(tafsir);
    } on Object catch (error, stackTrace) {
      return downloadFailure(
        'MaktabaRepository: getTafsirSurah failed for $cacheKey',
        error,
        stackTrace,
      );
    }
  }

  // Parsed tafsir already in memory, so a repeated open is instant
  Map<int, String>? tafsirSurahSnapshot(String slug, int surah) =>
      tafsirCache['$slug/$surah'];

  // Loads one Quran surah as supporting data for a tafsir
  Future<Result<List<PassageEntity>>> getQuranSurah(int number) async {
    try {
      final quranSurahs = await quran();
      if (number < 1 || number > quranSurahs.length) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.maktabaNoContent),
        );
      }
      return Result.success(quranSurahs[number - 1]);
    } on Object catch (error, stackTrace) {
      return downloadFailure(
        'MaktabaRepository: getQuranSurah failed for $number',
        error,
        stackTrace,
      );
    }
  }

  // Parsed Quran surah already in memory, or null before the text loads
  List<PassageEntity>? quranSurahSnapshot(int number) {
    final quran = quranSnapshot;
    if (quran == null || number < 1 || number > quran.length) return null;
    return quran[number - 1];
  }

  // Loads the Quran once, then reuses it for every tafsir
  Future<List<List<PassageEntity>>> quran() async {
    try {
      return await (quranFuture ??= loadQuran());
    } on Object {
      quranFuture = null;
      rethrow;
    }
  }

  Future<List<List<PassageEntity>>> loadQuran() async {
    final text = await loadText(MaktabaConstants.quranUrl, persist: false);
    final parsed = await compute(parseMaktabaQuran, text);
    quranSnapshot = parsed;
    return parsed;
  }
}

import 'package:dio/dio.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_parsers.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

mixin MaktabaRepositoryHadithMixin {
  AppLogger get logger;
  Map<String, List<PassageEntity>> get hadithCache;

  // Implemented by the files mixin.
  Future<String> fetchText(String url, {CancelToken? cancelToken});
  Result<T> fetchFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  );

  // Lists the sections of a hadith collection
  Future<Result<List<HadithSectionEntity>>> getHadithSections(
    BookEntity book,
  ) async {
    final sections = hadithSectionsSnapshot(book);
    if (sections == null) {
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBooksLoadError),
      );
    }
    return Result.success(sections);
  }

  // The section list comes from a bundled constant, so it needs no I/O
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book) {
    final sections = maktabaHadithSections[book.reference];
    if (sections == null) return null;
    final numbers = sections.keys.toList()..sort();
    return <HadithSectionEntity>[
      for (final number in numbers)
        HadithSectionEntity(number: number, title: sections[number] ?? ''),
    ];
  }

  // Fetches and parses one hadith section
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number, {
    CancelToken? cancelToken,
  }) async {
    final cacheKey = '${book.reference}/$number';
    try {
      final cached = hadithCache[cacheKey];
      if (cached != null) return Result.success(cached);

      final text = await fetchText(
        MaktabaConstants.hadithSectionUrl(book.reference, number),
        cancelToken: cancelToken,
      );
      final name = maktabaHadithSections[book.reference]?[number] ?? '';
      final passages = parseMaktabaHadithSection(text, name);
      hadithCache[cacheKey] = passages;
      return Result.success(passages);
    } on Object catch (error, stackTrace) {
      return fetchFailure(
        'MaktabaRepository: getHadithSection failed for $cacheKey',
        error,
        stackTrace,
      );
    }
  }

  // Parsed section already in memory, so a repeated open is instant
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number) =>
      hadithCache['${book.reference}/$number'];
}

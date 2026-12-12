import 'package:dio/dio.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

abstract class MaktabaSourceRepository {
  // Lists the sections of a hadith collection
  Future<Result<List<HadithSectionEntity>>> getHadithSections(BookEntity book);

  // Static hadith section list, available without I/O
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book);

  // Fetches and parses one hadith section
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number, {
    CancelToken? cancelToken,
  });

  // Parsed hadith section already held in memory, or null
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number);
}

import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

abstract class MaktabaSourceRepository {
  // Lists the sections of a hadith collection
  Future<Result<List<HadithSectionEntity>>> getHadithSections(BookEntity book);

  // Static hadith section list, available without I/O
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book);

  // Downloads and parses one hadith section
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number,
  );

  // Parsed hadith section already held in memory, or null
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number);

  // Downloads and parses one tafsir surah
  Future<Result<Map<int, String>>> getTafsirSurah(String slug, int surah);

  // Parsed tafsir already held in memory, or null
  Map<int, String>? tafsirSurahSnapshot(String slug, int surah);

  // Loads one Quran surah as supporting data for a tafsir
  Future<Result<List<PassageEntity>>> getQuranSurah(int number);

  // Parsed Quran surah already held in memory, or null
  List<PassageEntity>? quranSurahSnapshot(int number);
}

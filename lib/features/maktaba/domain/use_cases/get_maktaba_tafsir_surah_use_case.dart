import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaTafsirSurahUseCase {
  // Creates use case
  GetMaktabaTafsirSurahUseCase(this._repository);

  final MaktabaRepository _repository;

  // Downloads and parses one tafsir surah
  Future<Result<Map<int, String>>> call(String slug, int surah) =>
      _repository.getTafsirSurah(slug, surah);

  // Parsed tafsir already in memory, or null
  Map<int, String>? snapshot(String slug, int surah) =>
      _repository.tafsirSurahSnapshot(slug, surah);
}

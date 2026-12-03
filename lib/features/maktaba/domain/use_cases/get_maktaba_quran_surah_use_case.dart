import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaQuranSurahUseCase {
  // Creates use case
  GetMaktabaQuranSurahUseCase(this._repository);

  final MaktabaRepository _repository;

  // Loads one Quran surah as supporting data
  Future<Result<List<PassageEntity>>> call(int number) =>
      _repository.getQuranSurah(number);

  // Parsed Quran surah already in memory, or null
  List<PassageEntity>? snapshot(int number) =>
      _repository.quranSurahSnapshot(number);
}

import 'package:dio/dio.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaHadithSectionUseCase {
  // Creates use case
  GetMaktabaHadithSectionUseCase(this._repository);

  final MaktabaRepository _repository;

  // Fetches and parses one hadith section
  Future<Result<List<PassageEntity>>> call(
    BookEntity book,
    int number, {
    CancelToken? cancelToken,
  }) => _repository.getHadithSection(
    book,
    number,
    cancelToken: cancelToken,
  );

  // Parsed section already in memory, or null
  List<PassageEntity>? snapshot(BookEntity book, int number) =>
      _repository.hadithSectionSnapshot(book, number);
}

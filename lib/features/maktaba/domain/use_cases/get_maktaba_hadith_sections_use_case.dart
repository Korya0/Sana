import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaHadithSectionsUseCase {
  // Creates use case
  GetMaktabaHadithSectionsUseCase(this._repository);

  final MaktabaRepository _repository;

  // Lists the sections of a hadith collection
  Future<Result<List<HadithSectionEntity>>> call(BookEntity book) =>
      _repository.getHadithSections(book);

  // Static section list, available without I/O
  List<HadithSectionEntity>? snapshot(BookEntity book) =>
      _repository.hadithSectionsSnapshot(book);
}

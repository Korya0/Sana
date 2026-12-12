import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaCategoriesUseCase {
  // Creates use case
  GetMaktabaCategoriesUseCase(this._repository);

  final MaktabaRepository _repository;

  // Loads the category list with live counts
  Future<Result<List<MaktabaCategoryEntity>>> call() =>
      _repository.getCategories();
}

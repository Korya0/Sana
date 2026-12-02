import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class ClearMaktabaCacheUseCase {
  // Creates use case
  ClearMaktabaCacheUseCase(this._repository);

  final MaktabaRepository _repository;

  // Deletes every downloaded text
  Future<Result<void>> call() => _repository.clearCache();
}

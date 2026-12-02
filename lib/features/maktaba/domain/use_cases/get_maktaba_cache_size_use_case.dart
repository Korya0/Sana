import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaCacheSizeUseCase {
  // Creates use case
  GetMaktabaCacheSizeUseCase(this._repository);

  final MaktabaRepository _repository;

  // Reads the downloaded-text size in megabytes
  Future<Result<double>> call() => _repository.getCacheSizeMegabytes();
}

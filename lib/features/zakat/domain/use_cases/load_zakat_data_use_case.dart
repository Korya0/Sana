import 'package:sana/core/error/result.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';

class LoadZakatDataUseCase {
  // Creates use case
  const LoadZakatDataUseCase(this._repository);

  final ZakatRepository _repository;

  // Runs use case
  Future<Result<ZakatSavedDataEntity>> call() => _repository.load();
}

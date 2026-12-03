import 'package:sana/core/error/result.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';

class SaveZakatDataUseCase {
  // Creates use case
  const SaveZakatDataUseCase(this._repository);

  final ZakatRepository _repository;

  // Runs use case
  Future<Result<void>> call(ZakatSavedDataEntity data) =>
      _repository.save(data);
}

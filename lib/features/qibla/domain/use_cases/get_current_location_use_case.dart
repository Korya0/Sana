import 'package:sana/core/error/result.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';

class GetCurrentLocationUseCase {
  GetCurrentLocationUseCase(this._repository);

  final QiblaRepository _repository;

  // Current location
  Future<Result<QiblaLocation>> call() => _repository.getCurrentLocation();
}

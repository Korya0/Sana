import 'package:sana/core/error/result.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';

class GetLocationStreamUseCase {
  GetLocationStreamUseCase(this._repository);

  final QiblaRepository _repository;

  // Location stream
  Stream<Result<QiblaLocation>> call() => _repository.getLocationStream();
}

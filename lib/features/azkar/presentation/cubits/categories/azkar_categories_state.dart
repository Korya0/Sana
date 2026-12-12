import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';

sealed class AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesState();
}

final class AzkarCategoriesInitial extends AzkarCategoriesState {}

final class AzkarCategoriesLoading extends AzkarCategoriesState {}

final class AzkarCategoriesLoaded extends AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesLoaded(this.categories);

  final List<AzkarCategoryEntity> categories;
}

final class AzkarCategoriesPartial extends AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesPartial(this.categories, this.failure);

  final List<AzkarCategoryEntity> categories;

  // Failure when the list is partial.
  final Failure failure;
}

final class AzkarCategoriesEmpty extends AzkarCategoriesState {}

final class AzkarCategoriesError extends AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesError(this.failure);

  final Failure failure;
}

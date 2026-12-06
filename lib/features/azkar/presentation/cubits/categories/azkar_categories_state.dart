import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';

sealed class AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesState();
}

class AzkarCategoriesInitial extends AzkarCategoriesState {}

class AzkarCategoriesLoading extends AzkarCategoriesState {}

class AzkarCategoriesLoaded extends AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesLoaded(
    this.categories, {
    this.isPartial = false,
    this.message,
  });

  final List<AzkarCategoryEntity> categories;

  // True when the built-in list failed and only local categories are shown.
  final bool isPartial;

  // Failure message when the list is partial.
  final String? message;
}

class AzkarCategoriesEmpty extends AzkarCategoriesState {}

class AzkarCategoriesError extends AzkarCategoriesState {
  // Creates state
  const AzkarCategoriesError(this.message);

  final String message;
}

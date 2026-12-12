import 'package:flutter/foundation.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';

@immutable
sealed class CustomAzkarState {
  // Creates state
  const CustomAzkarState();
}

final class CustomAzkarInitial extends CustomAzkarState {
  // Creates state
  const CustomAzkarInitial();
}

final class CustomAzkarLoading extends CustomAzkarState {
  // Creates state
  const CustomAzkarLoading();
}

final class CustomAzkarLoaded extends CustomAzkarState {
  // Creates state
  const CustomAzkarLoaded(this.categories);

  final List<CustomCategoryEntity> categories;
}

final class CustomAzkarEmpty extends CustomAzkarState {
  // Creates state
  const CustomAzkarEmpty();
}

final class CustomAzkarError extends CustomAzkarState {
  // Creates state
  const CustomAzkarError(this.failure);

  final Failure failure;
}

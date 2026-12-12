import 'package:flutter/foundation.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/tasbeeh_item_entity.dart';
import 'package:sana/features/azkar/domain/extensions/tasbeeh_item_list_extensions.dart';

@immutable
sealed class TasbeehState {
  // Creates state
  const TasbeehState();
}

final class TasbeehInitial extends TasbeehState {}

final class TasbeehLoading extends TasbeehState {}

final class TasbeehError extends TasbeehState {
  // Creates state
  const TasbeehError(this.failure);

  final Failure failure;
}

final class TasbeehLoaded extends TasbeehState {
  // Creates state
  const TasbeehLoaded({required this.items, this.selectedItemId});

  final List<TasbeehItemEntity> items;
  final String? selectedItemId;

  // Returns selected item
  TasbeehItemEntity? get selectedItem {
    final id = selectedItemId;
    if (id == null) return null;
    return items.byId(id);
  }

  // Checks reset
  bool get canResetSelected => selectedItem?.canReset ?? false;

  // Returns recent items
  List<TasbeehItemEntity> get recentItems => items.sortedByRecentUse();

  // Copies state
  TasbeehLoaded copyWith({
    List<TasbeehItemEntity>? items,
    String? Function()? selectedItemId,
  }) => TasbeehLoaded(
    items: items ?? this.items,
    selectedItemId: selectedItemId != null
        ? selectedItemId()
        : this.selectedItemId,
  );
}

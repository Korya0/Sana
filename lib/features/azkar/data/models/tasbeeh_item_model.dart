import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/app_validators.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/domain/entities/tasbeeh_item_entity.dart';

class TasbeehItemModel extends TasbeehItemEntity {
  // Creates model
  const TasbeehItemModel({
    required super.id,
    required super.text,
    required super.currentCount,
    required super.lastUsedAt,
    super.targetCount,
    super.isCustom = true,
  });

  // Fixed fallback, so a corrupt timestamp never reorders the list between
  // reads.
  static final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  // Maps json
  factory TasbeehItemModel.fromJson(Map<String, dynamic> json) {
    final rawLastUsedAt = json[tasbeehLastUsedAtKey];
    final lastUsedAt = switch (rawLastUsedAt) {
      final String value => DateTime.tryParse(value) ?? _epoch,
      final int value => DateTime.fromMillisecondsSinceEpoch(value),
      _ => _epoch,
    };
    final rawTarget = json[tasbeehTargetCountKey];
    final targetCount = switch (rawTarget) {
      final int value when value > 0 && value <= AppConstants.tasbeehMaxCount =>
        value,
      _ => null,
    };
    final rawCount = json[tasbeehCurrentCountKey];
    final rawText = json[tasbeehTextKey];

    return TasbeehItemModel(
      id: (json[tasbeehIdKey] as String?) ?? '',
      text: rawText is String ? AppValidators.collapseWhitespace(rawText) : '',
      currentCount: rawCount is int
          ? rawCount.clamp(0, AppConstants.tasbeehMaxCount).toInt()
          : 0,
      targetCount: targetCount,
      lastUsedAt: lastUsedAt,
      isCustom: (json[tasbeehIsCustomKey] as bool?) ?? true,
    );
  }

  // Maps entity
  factory TasbeehItemModel.fromEntity(TasbeehItemEntity entity) =>
      TasbeehItemModel(
        id: entity.id,
        text: entity.text,
        currentCount: entity.currentCount,
        targetCount: entity.targetCount,
        lastUsedAt: entity.lastUsedAt,
        isCustom: entity.isCustom,
      );

  // Maps json
  Map<String, dynamic> toJson() => {
    tasbeehIdKey: id,
    tasbeehTextKey: text,
    tasbeehCurrentCountKey: currentCount,
    tasbeehTargetCountKey: targetCount,
    tasbeehLastUsedAtKey: lastUsedAt.toIso8601String(),
    tasbeehIsCustomKey: isCustom,
  };
}

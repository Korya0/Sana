import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/domain/extensions/custom_category_id_extension.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_cleaner.dart';
import 'package:sana/features/azkar/domain/repositories/custom_category_repository.dart';
import 'package:sana/features/azkar/domain/use_cases/delete_custom_category_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_categories_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_zikrs_by_category_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_state.dart';
import 'package:sana/features/azkar/presentation/cubits/common/counter_increment_result.dart';

class AzkarCubit extends Cubit<AzkarState> {
  // Creates cubit
  AzkarCubit(
    this._getZikrsByCategoryUseCase,
    this._getCategoriesUseCase,
    this._deleteCustomCategoryUseCase,
    this._customCategoryRepository, {
    AzkarReminderCleaner? reminderCleaner,
  }) : _reminderCleaner = reminderCleaner,
       super(AzkarInitial());

  final GetZikrsByCategoryUseCase _getZikrsByCategoryUseCase;
  final GetAzkarCategoriesUseCase _getCategoriesUseCase;
  final DeleteCustomCategoryUseCase _deleteCustomCategoryUseCase;
  final CustomCategoryRepository _customCategoryRepository;
  final AzkarReminderCleaner? _reminderCleaner;

  // Loads azkar
  Future<void> loadAzkar(
    String categoryKey, {
    String? categoryTitle,
  }) async {
    emit(AzkarLoading());

    final result = await _getZikrsByCategoryUseCase(categoryKey);
    if (isClosed) return;

    switch (result) {
      case Success(data: final azkar):
        if (azkar.isEmpty) {
          // An unknown key (a mistyped or stale deep link) must land on
          // the not-found state, not on the empty-category state: the
          // category itself has to exist for "empty" to be true.
          final exists = await _categoryExists(categoryKey);
          if (isClosed) return;
          emit(
            exists
                ? AzkarEmpty()
                : const AzkarError(
                    GeneralFailure(message: AppStrings.pageNotFound),
                  ),
          );
          return;
        }
        final isCustom = categoryKey.isCustomCategoryId;
        var isModified = false;
        if (!isCustom) {
          final customCheck = await _customCategoryRepository
              .getCustomCategoryById(categoryKey);
          if (isClosed) return;
          isModified =
              customCheck is Success<CustomCategoryEntity?> &&
              customCheck.data != null;
        }

        final resolvedTitle = await _resolveTitle(categoryKey, categoryTitle);
        if (isClosed) return;

        emit(
          AzkarLoaded(
            azkar: azkar,
            counters: {for (final ZikrEntity zikr in azkar) zikr.id: 0},
            resolvedTitle: resolvedTitle,
            isCustom: isCustom,
            isModified: isModified,
          ).normalizedSelection(),
        );
      case FailureResult(:final failure):
        emit(AzkarError(failure));
    }
  }

  // Increments zikr
  CounterIncrementResult incrementZikr(int zikrId) {
    final currentState = state;
    if (currentState is! AzkarLoaded) return const CounterIgnored();

    final index = currentState.azkar.indexWhere((zikr) => zikr.id == zikrId);
    if (index == -1) return const CounterIgnored();

    final zikr = currentState.azkar[index];
    final currentCount = currentState.counters[zikrId] ?? 0;
    if (currentCount >= zikr.count) return const CounterIgnored();

    final newCount = currentCount + 1;
    emit(
      currentState.copyWith(
        counters: {...currentState.counters, zikrId: newCount},
      ),
    );
    _normalizeSelection();

    if (newCount >= zikr.count) {
      return const CounterCompleted();
    }

    return const CounterIncremented();
  }

  // Selects the previous zikr
  void selectPreviousZikr() {
    final current = state;
    if (current is! AzkarLoaded) return;
    final index = current.currentIndex;
    if (index == 0) return;
    emit(current.copyWith(selectedIndex: () => index - 1));
  }

  // Selects the next zikr, wrapping to the first incomplete one
  void selectNextZikr() {
    final current = state;
    if (current is! AzkarLoaded) return;
    final index = current.currentIndex;
    if (index < current.azkar.length - 1) {
      emit(current.copyWith(selectedIndex: () => index + 1));
      return;
    }

    final firstIncompleteIndex = current.firstIncompleteIndex;
    if (firstIncompleteIndex != null && firstIncompleteIndex != index) {
      emit(current.copyWith(selectedIndex: () => firstIncompleteIndex));
    }
  }

  // Decrements zikr without going below zero
  bool decrementZikr(int zikrId) {
    final currentState = state;
    if (currentState is! AzkarLoaded) return false;

    final index = currentState.azkar.indexWhere((zikr) => zikr.id == zikrId);
    if (index == -1) return false;

    final currentCount = currentState.counters[zikrId] ?? 0;
    if (currentCount <= 0) return false;

    emit(
      currentState.copyWith(
        counters: {...currentState.counters, zikrId: currentCount - 1},
      ),
    );
    _normalizeSelection();

    return true;
  }

  // Resets counter
  void resetCounter(int zikrId) {
    final currentState = state;
    if (currentState is! AzkarLoaded) return;

    emit(
      currentState.copyWith(
        counters: {...currentState.counters, zikrId: 0},
      ),
    );
    _normalizeSelection();
  }

  // Applies updates
  void applyCategoryUpdate(
    List<ZikrEntity> azkar, {
    required bool isModified,
    String? resolvedTitle,
  }) {
    final currentState = state;
    if (currentState is! AzkarLoaded) return;
    if (azkar.isEmpty) {
      emit(AzkarEmpty());
      return;
    }

    final updatedCounters = <int, int>{};
    for (final zikr in azkar) {
      final previousCount = currentState.counters[zikr.id] ?? 0;
      updatedCounters[zikr.id] = previousCount > zikr.count
          ? zikr.count
          : previousCount;
    }

    emit(
      currentState.copyWith(
        azkar: azkar,
        counters: updatedCounters,
        resolvedTitle: resolvedTitle,
        isModified: isModified,
      ),
    );
    _normalizeSelection();
  }

  // Applies a saved category
  void applySavedCategory(CustomCategoryEntity saved) {
    final current = state;
    if (current is! AzkarLoaded) return;
    applyCategoryUpdate(
      saved.azkar,
      isModified: !current.isCustom,
      resolvedTitle: saved.name,
    );
  }

  // Resets category
  Future<Result<void>> restoreCategory(
    String categoryKey, {
    String? categoryTitle,
  }) async {
    final result = await _deleteCustomCategoryUseCase(categoryKey);
    if (isClosed) return result;
    switch (result) {
      case Success():
        await loadAzkar(categoryKey, categoryTitle: categoryTitle);
        return const Result.success(null);
      case FailureResult():
        return result;
    }
  }

  // Deletes category
  Future<Result<void>> deleteCustomCategory(String categoryKey) async {
    final result = await _deleteCustomCategoryUseCase(categoryKey);
    if (result is Success<void>) {
      await _reminderCleaner?.deleteByCategory(categoryKey);
    }
    return result;
  }

  // Keeps the selection on a valid zikr after progress changes
  void _normalizeSelection() {
    final current = state;
    if (current is! AzkarLoaded) return;
    final normalized = current.normalizedSelection();
    if (identical(normalized, current)) return;
    emit(normalized);
  }

  // Whether [categoryKey] names a real category. A failed lookup is not
  // proof of absence, so it counts as existing (the empty state).
  Future<bool> _categoryExists(String categoryKey) async {
    if (categoryKey.isCustomCategoryId) {
      final custom = await _customCategoryRepository.getCustomCategoryById(
        categoryKey,
      );
      return custom is FailureResult ||
          (custom is Success<CustomCategoryEntity?> && custom.data != null);
    }

    final categories = await _getCategoriesUseCase();
    if (categories is! Success<List<AzkarCategoryEntity>>) return true;
    return categories.data.any((category) => category.key == categoryKey);
  }

  // Resolves title
  Future<String> _resolveTitle(String categoryKey, String? fallback) async {
    final isBuiltIn = !categoryKey.isCustomCategoryId;
    // Built-in names are app-owned; never trust a caller-supplied title.
    if (!isBuiltIn) {
      if (fallback != null) return fallback;

      // Deep links may lack a title, so resolve the stored custom name.
      final custom = await _customCategoryRepository.getCustomCategoryById(
        categoryKey,
      );
      if (isClosed) return fallback ?? AppStrings.azkarTitle;
      if (custom is Success<CustomCategoryEntity?>) {
        final category = custom.data;
        if (category != null) return category.name;
      }
      return fallback ?? AppStrings.azkarTitle;
    }

    final result = await _getCategoriesUseCase();
    if (isClosed || result is! Success<List<AzkarCategoryEntity>>) {
      return fallback ?? AppStrings.azkarTitle;
    }

    for (final category in result.data) {
      if (category.key == categoryKey) return category.title;
    }
    return fallback ?? AppStrings.azkarTitle;
  }
}

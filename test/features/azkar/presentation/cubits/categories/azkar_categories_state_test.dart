import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/categories/azkar_categories_state.dart';

void main() {
  group('AzkarCategoriesState', () {
    test('AzkarCategoriesLoaded stores categories', () {
      const categories = [
        AzkarCategoryEntity(key: 'morning', title: 'صباح', cardTitle: 'صباح'),
      ];
      const state = AzkarCategoriesLoaded(categories);

      expect(state.categories, same(categories));
    });

    test('AzkarCategoriesPartial stores categories and failure', () {
      const state = AzkarCategoriesPartial(
        [],
        CacheFailure(message: 'boom'),
      );
      expect(state.categories, isEmpty);
      expect(state.failure.message, 'boom');
    });

    test('AzkarCategoriesError stores the failure', () {
      const state = AzkarCategoriesError(CacheFailure(message: 'boom'));

      expect(state.failure.message, 'boom');
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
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
      expect(state.isPartial, isFalse);
    });

    test('AzkarCategoriesLoaded stores isPartial when set', () {
      const state = AzkarCategoriesLoaded([], isPartial: true, message: 'boom');
      expect(state.isPartial, isTrue);
      expect(state.message, 'boom');
    });

    test('AzkarCategoriesError stores the message', () {
      const state = AzkarCategoriesError('boom');

      expect(state.message, 'boom');
    });
  });
}

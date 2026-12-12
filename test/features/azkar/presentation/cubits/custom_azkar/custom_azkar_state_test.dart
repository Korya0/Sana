import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/custom_category_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/custom_azkar/custom_azkar_state.dart';

void main() {
  group('CustomAzkarState', () {
    test('CustomAzkarLoaded stores categories', () {
      const categories = [
        CustomCategoryEntity(id: 'custom_1', name: 'ورد', azkar: []),
      ];
      const state = CustomAzkarLoaded(categories);

      expect(state.categories, same(categories));
      expect(state.categories.single.id, 'custom_1');
    });

    test('CustomAzkarError stores the failure', () {
      const state = CustomAzkarError(CacheFailure(message: 'boom'));

      expect(state.failure.message, 'boom');
    });
  });
}

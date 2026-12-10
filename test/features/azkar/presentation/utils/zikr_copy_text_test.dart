import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/azkar/presentation/utils/zikr_copy_text.dart';

void main() {
  group('buildZikrCopyText', () {
    test('wraps each share section without a divider', () {
      expect(
        buildZikrCopyText(
          categoryTitle: 'أذكار الزواج',
          zikrText: 'اللهم بارك لهما',
          description: 'دعاء للزوجين بالخير',
        ),
        '«أذكار الزواج»\n\n'
        '«اللهم بارك لهما»\n\n'
        '«فضل الذكر: دعاء للزوجين بالخير»',
      );
    });

    test('omits an empty virtue section', () {
      expect(
        buildZikrCopyText(
          categoryTitle: 'أذكار الزواج',
          zikrText: 'اللهم بارك لهما',
          description: '  ',
        ),
        '«أذكار الزواج»\n\n«اللهم بارك لهما»',
      );
    });
  });
}

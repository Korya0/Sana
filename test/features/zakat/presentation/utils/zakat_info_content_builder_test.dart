import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_info_topic.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_info_content_builder.dart';

void main() {
  group('ZakatInfoContentBuilder', () {
    test(
      'returns non-empty title and at least one section for every topic',
      () {
        for (final topic in ZakatInfoTopic.values) {
          final content = ZakatInfoContentBuilder.forTopic(topic);

          expect(content.title, isNotEmpty, reason: topic.name);
          expect(content.sections, isNotEmpty, reason: topic.name);
          for (final section in content.sections) {
            expect(section.body, isNotEmpty, reason: topic.name);
          }
        }
      },
    );
  });
}

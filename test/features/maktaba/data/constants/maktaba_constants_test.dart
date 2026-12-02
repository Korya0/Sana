import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_category.dart';

void main() {
  group('MaktabaConstants', () {
    test('builds the tafsir url', () {
      expect(
        MaktabaConstants.tafsirUrl('ar-tafsir-muyassar', 2),
        'https://raw.githubusercontent.com/spa5k/tafsir_api/main/tafsir/'
        'ar-tafsir-muyassar/2.json',
      );
    });

    test('builds the hadith section url', () {
      expect(
        MaktabaConstants.hadithSectionUrl('ara-bukhari', 3),
        'https://raw.githubusercontent.com/fawazahmed0/hadith-api/1/editions/'
        'ara-bukhari/sections/3.json',
      );
    });

    test('builds the openiti url', () {
      expect(
        MaktabaConstants.openitiUrl('data/x/x.y/x.y'),
        'https://raw.githubusercontent.com/OpenITI/RELEASE/master/'
        'data/x/x.y/x.y',
      );
    });

    test('mirrors a raw github url through jsDelivr', () {
      expect(
        MaktabaConstants.mirrorUrl(
          'https://raw.githubusercontent.com/spa5k/tafsir_api/main/tafsir/'
          'ar-tafsir-muyassar/2.json',
        ),
        'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@main/tafsir/'
        'ar-tafsir-muyassar/2.json',
      );
    });

    test('leaves a non-github url unchanged', () {
      expect(
        MaktabaConstants.mirrorUrl('https://example.com/book.txt'),
        'https://example.com/book.txt',
      );
    });

    test('keeps the search and large-book limits', () {
      expect(MaktabaConstants.searchLimit, 200);
      expect(MaktabaConstants.passageSearchLimit, 300);
      expect(MaktabaConstants.largeBookKb, 15 * 1024);
    });
  });

  group('maktaba sources', () {
    test('lists nine hadith collections with unique editions', () {
      expect(maktabaHadithSources, hasLength(9));
      expect(
        maktabaHadithSources.map((source) => source.edition).toSet(),
        hasLength(9),
      );
    });

    test('lists eight tafsirs with unique ids', () {
      expect(maktabaTafsirSources, hasLength(8));
      expect(
        maktabaTafsirSources.map((source) => source.id).toSet(),
        hasLength(8),
      );
    });

    test('category order matches the category enum', () {
      expect(maktabaCategoryOrder, hasLength(MaktabaCategory.values.length));
      for (final category in MaktabaCategory.values) {
        expect(maktabaCategoryOrder, contains(category.key));
      }
    });
  });
}

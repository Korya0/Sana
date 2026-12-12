import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_catalog_parser.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_hadith_parser.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_openiti_parser.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

void main() {
  group('parseMaktabaCatalog', () {
    test('maps a row to an OpenITI book and builds its file path', () {
      final books = parseMaktabaCatalog(
        jsonEncode([
          [
            '0001Author.Book.JK000001-ara1',
            'كتاب التوحيد',
            'المؤلف',
            1206,
            40,
            'aqeedah',
            0,
          ],
        ]),
      );

      expect(books, hasLength(1));
      final book = books.single;
      expect(book.title, 'كتاب التوحيد');
      expect(book.authorDeathYear, 1206);
      expect(book.categoryKey, 'aqeedah');
      expect(book.kind, BookKind.openiti);
      expect(
        book.reference,
        'data/0001Author/0001Author.Book/0001Author.Book.JK000001-ara1',
      );
      expect(book.isShia, isFalse);
    });

    test('drops a row whose title carries Latin letters', () {
      final books = parseMaktabaCatalog(
        jsonEncode([
          ['0002Author.Book.JK000002-ara1', 'Diwan', 'المؤلف', 0, 1, 'adab', 0],
        ]),
      );

      expect(books, isEmpty);
    });

    test('keeps the Shia tag so the internal filter can hide it', () {
      final books = parseMaktabaCatalog(
        jsonEncode([
          ['0003Author.Book.JK000003-ara1', 'كتاب', 'مؤلف', 0, 1, 'turath', 1],
        ]),
      );

      expect(books.single.isShia, isTrue);
    });
  });

  group('parseMaktabaOpeniti', () {
    const text =
        '#META#Header#End#\n'
        r'### $ كتاب التوحيد'
        '\n'
        'PageV01P001\n'
        'أول نص الباب.\n'
        'PageV01P002\n'
        'ثم بقية النص.\n'
        '### | باب فضل التوحيد\n'
        'نص الباب الثاني.\n';

    test('splits the text into chapters with page references', () {
      final parsed = parseMaktabaOpeniti(text);

      expect(parsed.sections.map((section) => section.name), [
        'كتاب التوحيد',
        'باب فضل التوحيد',
      ]);
      expect(parsed.sections.first.count, 2);
      expect(parsed.sections.last.count, 1);
      expect(parsed.passages.first.reference, '1:1');
      expect(parsed.passages.first.text, 'أول نص الباب.');
    });

    test('strips the source markup from the readable text', () {
      final parsed = parseMaktabaOpeniti(
        '#META#Header#End#\n# كتاب\nPageV01P001\nنص @QB@ مع ~~حذف~~ وتنظيف.\n',
      );

      expect(parsed.passages.first.text.contains('@'), isFalse);
      expect(parsed.passages.first.text.contains('~'), isFalse);
    });
  });

  group('parseMaktabaHadithSection', () {
    test('arabizes the grade and keeps the hadith number', () {
      final passages = parseMaktabaHadithSection(
        jsonEncode({
          'hadiths': [
            {
              'hadithnumber': 7,
              'text': 'إنما الأعمال بالنيات.',
              'grades': [
                {'grade': 'Sahih'},
              ],
            },
          ],
        }),
        'بدء الوحي',
      );

      expect(passages.single.reference, '7');
      expect(passages.single.note, 'صحيح');
      expect(passages.single.section, 'بدء الوحي');
    });

    test('drops a grade that stays partly Latin', () {
      final passages = parseMaktabaHadithSection(
        jsonEncode({
          'hadiths': [
            {
              'hadithnumber': 1,
              'text': 'نص.',
              'grades': [
                {'grade': 'Sahih according to X'},
              ],
            },
          ],
        }),
        'باب',
      );

      expect(passages.single.note, isNull);
    });
  });
}

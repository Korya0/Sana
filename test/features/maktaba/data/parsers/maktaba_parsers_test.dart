import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_parsers.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

void main() {
  group('maktabaOpenitiPath', () {
    test('builds the data path from a dotted uri', () {
      expect(
        maktabaOpenitiPath('0800IbnKatheer.Sirah'),
        'data/0800IbnKatheer/0800IbnKatheer.Sirah/0800IbnKatheer.Sirah',
      );
    });

    test('returns a dotless uri unchanged', () {
      expect(maktabaOpenitiPath('plain'), 'plain');
    });
  });

  group('parseMaktabaCatalog', () {
    test('maps a catalog row to a book', () {
      final json = jsonEncode(<dynamic>[
        <dynamic>[
          '0800IbnKatheer.Tafsir',
          'تفسير ابن كثير',
          'ابن كثير',
          774,
          2048,
          'tafsir',
          0,
        ],
      ]);

      final books = parseMaktabaCatalog(json);

      expect(books, hasLength(1));
      final book = books.single;
      expect(book.id, '0800IbnKatheer.Tafsir');
      expect(book.title, 'تفسير ابن كثير');
      expect(book.author, 'ابن كثير');
      expect(book.categoryKey, 'tafsir');
      expect(book.kind, BookKind.openiti);
      expect(book.sizeKb, 2048);
      expect(book.authorDeathYear, 774);
      expect(book.isShia, isFalse);
      expect(book.normalized, contains('ابن كثير'));
      expect(book.reference, startsWith('data/0800IbnKatheer/'));
    });

    test('marks Shia-tagged rows and tolerates missing values', () {
      final json = jsonEncode(<dynamic>[
        <dynamic>['x.y', null, null, null, null, null, 1],
      ]);

      final book = parseMaktabaCatalog(json).single;

      expect(book.title, '');
      expect(book.author, '');
      expect(book.sizeKb, 0);
      expect(book.authorDeathYear, 0);
      expect(book.isShia, isTrue);
    });
  });

  group('parseMaktabaQuran', () {
    test('groups verses into 114 surahs', () {
      final json = jsonEncode(<String, dynamic>{
        'quran': <dynamic>[
          <String, dynamic>{'chapter': 1, 'verse': 1, 'text': 'بِسْمِ اللَّهِ'},
          <String, dynamic>{'chapter': 1, 'verse': 2, 'text': 'الْحَمْدُ'},
          <String, dynamic>{'chapter': 2, 'verse': 1, 'text': 'الم'},
        ],
      });

      final surahs = parseMaktabaQuran(json);

      expect(surahs, hasLength(114));
      expect(surahs[0], hasLength(2));
      expect(surahs[0].first.reference, '1:1');
      expect(surahs[0].first.section, '1');
      expect(surahs[1].single.reference, '2:1');
      expect(surahs[2], isEmpty);
    });
  });

  group('parseMaktabaTafsirSurah', () {
    test('maps ayah numbers to tafsir text', () {
      final json = jsonEncode(<dynamic>[
        <String, dynamic>{'ayah': 1, 'text': 'تفسير الآية الأولى'},
        <String, dynamic>{'ayah': '2', 'text': 'تفسير الآية الثانية'},
        <String, dynamic>{'ayah': 'bad', 'text': 'ignored'},
      ]);

      final tafsir = parseMaktabaTafsirSurah(json);

      expect(tafsir, <int, String>{
        1: 'تفسير الآية الأولى',
        2: 'تفسير الآية الثانية',
      });
    });

    test('strips markup symbols from the tafsir text', () {
      final json = jsonEncode(<dynamic>[
        <String, dynamic>{'ayah': 1, 'text': 'شرح {آية} \$'},
      ]);

      expect(parseMaktabaTafsirSurah(json), <int, String>{1: 'شرح آية'});
    });
  });

  group('parseMaktabaHadithSection', () {
    test('maps a hadith with grades and a numeric reference', () {
      final json = jsonEncode(<String, dynamic>{
        'hadiths': <dynamic>[
          <String, dynamic>{
            'hadithnumber': 12,
            'text': 'إنما الأعمال بالنيات',
            'grades': <dynamic>[
              <String, dynamic>{'name': 'Albani', 'grade': 'Sahih'},
              <String, dynamic>{'grade': 'Hasan'},
            ],
          },
        ],
      });

      final passages = parseMaktabaHadithSection(json, 'بدء الوحي');

      final passage = passages.single;
      expect(passage.section, 'بدء الوحي');
      expect(passage.reference, '12');
      expect(passage.text, 'إنما الأعمال بالنيات');
      expect(passage.note, 'صحيح · حسن');
      expect(passage.normalized, contains('الاعمال'));
    });

    test('strips markup symbols from the hadith text', () {
      final json = jsonEncode(<String, dynamic>{
        'hadiths': <dynamic>[
          <String, dynamic>{
            'hadithnumber': 3,
            'text': 'قال {ربنا الله} * ثم',
          },
        ],
      });

      final passage = parseMaktabaHadithSection(json, 'قسم').single;

      expect(passage.text, 'قال ربنا الله ثم');
    });

    test('keeps a decimal reference and omits an empty note', () {
      final json = jsonEncode(<String, dynamic>{
        'hadiths': <dynamic>[
          <String, dynamic>{'hadithnumber': 1.5, 'text': 'text'},
        ],
      });

      final passage = parseMaktabaHadithSection(json, 'Section').single;

      expect(passage.reference, '1.5');
      expect(passage.note, isNull);
    });
  });

  group('parseMaktabaOpeniti', () {
    test('extracts pages, chapters and merged paragraphs', () {
      const text = '''
#META#Header#End#
#META#Title: Test
### | 1. باب العلم
السطر الأول من الباب.
السطر الثاني يتبعه.
PageV01P002
نص آخر بعد كسر الصفحة.
''';

      final parsed = parseMaktabaOpeniti(text);

      expect(parsed.passages, hasLength(2));
      expect(parsed.passages.first.section, '1. باب العلم');
      expect(parsed.passages.first.reference, '1:1');
      expect(parsed.passages.first.text, contains('السطر الأول'));
      expect(parsed.passages.last.reference, '1:2');
      expect(parsed.sections.single.name, '1. باب العلم');
      expect(parsed.sections.single.count, 2);
    });

    test(
      'derives the chapter title from the next line when heading is numbering only',
      () {
        const text = '''
#META#Header#End#
### | 2.
عنوان الباب
نص الباب
''';

        final parsed = parseMaktabaOpeniti(text);

        expect(parsed.passages.single.section, 'عنوان الباب');
      },
    );

    test('strips cover images, QUR tags, pipes and asterisks', () {
      const text = '''
#META#Header#End#
![cover](https://books.rafed.net/Books/1121_alehtejaj-01-02/images/image002.gif)
### ||| * بسم الله الرحمن الرحيم
~~الحمد لله ( @QUR@014 وربك يخلق ما يشاء ويختار
||في ذكر طرف|
''';

      final parsed = parseMaktabaOpeniti(text);

      expect(parsed.passages, hasLength(1));
      final passage = parsed.passages.single;
      expect(passage.section, 'بسم الله الرحمن الرحيم');
      expect(passage.text, isNot(contains('cover')));
      expect(passage.text, isNot(contains('QUR')));
      expect(passage.text, isNot(contains('014')));
      expect(passage.text, isNot(contains('@')));
      expect(passage.text, isNot(contains('|')));
      expect(passage.text, isNot(contains('*')));
      expect(passage.text, contains('الحمد لله'));
      expect(passage.text, contains('في ذكر طرف'));
    });

    test('strips markup symbols used across OpenITI books', () {
      const text = r'''
#META#Header#End#
### || فصل
# قال تعالى ^ {إن الذين قالوا ربنا الله} [فصلت: 30] $ %
~~قد كان بعدك أنباء %~% وهنبثة \ ح \
# <
~~نص [توضيح] عادي
''';

      final parsed = parseMaktabaOpeniti(text);

      expect(parsed.passages, hasLength(1));
      final body = parsed.passages.single.text;
      for (final char in <String>[
        '^',
        '{',
        '}',
        '[',
        ']',
        r'$',
        '%',
        '~',
        r'\',
        '<',
        '>',
      ]) {
        expect(body, isNot(contains(char)), reason: 'leftover markup: $char');
      }
      expect(body, contains('إن الذين قالوا ربنا الله'));
      expect(body, contains('فصلت: 30'));
      expect(body, contains('قد كان بعدك أنباء وهنبثة'));
      expect(body, contains('نص توضيح عادي'));
    });

    test('ignores metadata and strips markdown markers', () {
      const text = '''
#META#Header#End#
# سطر عنوان
~~ فقرة نصية
''';

      final parsed = parseMaktabaOpeniti(text);

      expect(parsed.passages, hasLength(1));
      expect(parsed.passages.single.text, 'سطر عنوان فقرة نصية');
    });
  });
}

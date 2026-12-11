import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';

void main() {
  group('AppStrings', () {
    test('formats the character counter', () {
      expect(AppStrings.charCounter(12, 200), '12 / 200');
    });

    test('formats the tasbeeh target max error', () {
      expect(
        AppStrings.tasbeehTargetMaxError(9999),
        'الحد الأقصى للعدد هو 9999',
      );
    });

    test('formats the completed azkar count', () {
      expect(AppStrings.readAzkarCount(1, 13), 'قرأت 1 من 13');
    });
  });

  group('AppStrings copy contract', () {
    final source = File(
      'lib/core/constants/app_strings.dart',
    ).readAsStringSync();

    final constStrings = RegExp(
      r"static const String (\w+) =\s*'([^']*)'",
    ).allMatches(source).toList();

    // A member referenced again anywhere under lib/ (including composition
    // inside app_strings.dart itself, e.g. salawatRepeatMinuteUnit) has a
    // reader; its declaration alone does not count.
    final libCorpus = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join('\n');

    test('has no member used only at its declaration', () {
      final members = RegExp(
        r'static (?:const String|String) (\w+)',
      ).allMatches(source).map((match) => match.group(1)!).toSet();

      final dead = members.where((name) {
        final occurrences = RegExp(
          '\\b${RegExp.escape(name)}\\b',
        ).allMatches(libCorpus);
        return occurrences.length < 2;
      }).toList();

      expect(dead, isEmpty, reason: 'dead AppStrings members: $dead');
    });

    test('uses no exclamation mark or ellipsis in string literals', () {
      final literals = RegExp(
        r"'([^']*)'",
      ).allMatches(source).map((match) => match.group(1)!);

      for (final literal in literals) {
        expect(literal, isNot(contains('!')), reason: literal);
        expect(literal, isNot(contains('…')), reason: literal);
      }
    });

    test('reserves the Arabic question mark for dialog keys', () {
      for (final match in constStrings) {
        final name = match.group(1)!;
        final value = match.group(2)!;
        if (value.contains('؟')) {
          expect(name, contains('Dialog'), reason: name);
        }
      }
    });

    test('has no duplicate const string values', () {
      final seen = <String, String>{};
      for (final match in constStrings) {
        final name = match.group(1)!;
        final value = match.group(2)!;
        final previous = seen[value];
        expect(
          previous,
          isNull,
          reason: '$name duplicates the value of $previous',
        );
        seen[value] = name;
      }
    });
  });
}

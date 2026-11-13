import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/middle_verb_pattern_utils.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('verbPatternExampleLabel', () {
    test('maps each middle verb pattern theme id', () {
      expect(
        verbPatternExampleLabel(middleVerbType1ThemeId),
        '1형식 예문 (S + V)',
      );
      expect(
        verbPatternExampleLabel(middleVerbType3ThemeId),
        '3형식 예문 (S + V + O)',
      );
      expect(verbPatternExampleLabel('middle_people_emotions'), isNull);
    });
  });

  group('middle_words verb pattern themes', () {
    test('loads five themes with real-life examples', () async {
      final raw = await rootBundle.loadString('assets/words/middle_words.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final themes = (json['themes'] as List).cast<Map<String, dynamic>>();

      for (final themeId in middleVerbPatternThemeIds) {
        final theme = themes.firstWhere((t) => t['id'] == themeId);
        final words = (theme['words'] as List).cast<Map<String, dynamic>>();
        expect(words.length, greaterThanOrEqualTo(14));
        for (final word in words) {
          final exampleEn = word['example_en'] as String;
          final exampleKo = word['example_ko'] as String;
          expect(exampleEn.trim(), isNotEmpty);
          expect(exampleKo.trim(), isNotEmpty);
          expect(exampleEn.length, greaterThan(12));
        }
      }
    });

    test('parses example fields into WordEntry', () {
      const entry = WordEntry(
        en: 'give',
        ko: '주다',
        pos: 'verb',
        exampleEn: 'Mom gave me a warm scarf for winter.',
        exampleKo: '엄마가 겨울용 따뜻한 목도리를 나에게 주셨어.',
      );
      expect(entry.exampleEn, contains('gave me'));
      expect(entry.exampleKo, isNotEmpty);
    });
  });
}
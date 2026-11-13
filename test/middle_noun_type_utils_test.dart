import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/middle_grammar_theme_utils.dart';
import 'package:morpheusmath/features/word_training/domain/middle_noun_type_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('nounTypeExampleLabel', () {
    test('maps each middle noun type theme id', () {
      expect(
        nounTypeExampleLabel(middleNounCompoundThemeId),
        '복합명사 예문',
      );
      expect(
        nounTypeExampleLabel(middleNounMaterialThemeId),
        '물질명사 예문',
      );
      expect(nounTypeExampleLabel('middle_verb_type1'), isNull);
    });
  });

  group('grammarThemeExampleLabel', () {
    test('resolves verb and noun grammar themes', () {
      expect(
        grammarThemeExampleLabel('middle_verb_type2'),
        '2형식 예문 (S + V + C)',
      );
      expect(
        grammarThemeExampleLabel(middleNounAbstractThemeId),
        '추상명사 예문',
      );
      expect(isMiddleGrammarTheme(middleNounProperThemeId), isTrue);
    });
  });

  group('middle_words noun type themes', () {
    test('loads six noun themes with examples', () async {
      final raw =
          await rootBundle.loadString('assets/words/middle_noun_types.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final themes = (json['themes'] as List).cast<Map<String, dynamic>>();

      for (final themeId in middleNounTypeThemeIds) {
        final theme = themes.firstWhere((t) => t['id'] == themeId);
        final words = (theme['words'] as List).cast<Map<String, dynamic>>();
        expect(words.length, greaterThanOrEqualTo(20));
        final seen = <String>{};
        for (final word in words) {
          expect(word['pos'], 'noun');
          expect((word['example_en'] as String).trim(), isNotEmpty);
          expect((word['example_ko'] as String).trim(), isNotEmpty);
          final en = (word['en'] as String).toLowerCase();
          expect(seen.add(en), isTrue, reason: 'duplicate in $themeId: $en');
        }
      }
    });
  });
}
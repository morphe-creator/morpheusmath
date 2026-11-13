import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_problem_guidelines.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

/// 중등 수동태 숙어 (be + 과거분사 + 전치사)
void main() {
  late Map<String, dynamic> root;
  late List<Map<String, dynamic>> themes;

  setUpAll(() {
    final file = File('assets/words/middle_passive_idioms.json');
    expect(file.existsSync(), isTrue, reason: 'middle_passive_idioms.json missing');
    root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    themes = (root['themes'] as List).cast<Map<String, dynamic>>();
  });

  test('3 themes after prepositions · with / in-for-at / of-to-on', () {
    expect(themes.length, 3);
    expect(
      themes.map((t) => t['id']).toList(),
      [
        WordProblemGuidelines.passiveWithThemeId,
        WordProblemGuidelines.passiveInForAtThemeId,
        WordProblemGuidelines.passiveOfToOnThemeId,
      ],
    );
    for (final t in themes) {
      expect(t['grade'], 'middle');
      expect(t['quiz_type'], 'cloze_handwriting');
      expect(t['pos'], 'phrase');
    }
  });

  test('each theme has ≥15 words matching groups + cloze', () {
    for (final t in themes) {
      final id = t['id'] as String;
      final words = (t['words'] as List).cast<Map<String, dynamic>>();
      final groups = (t['groups'] as List).cast<Map<String, dynamic>>();
      expect(words.length, greaterThanOrEqualTo(15), reason: id);
      expect(words.length, groups.length, reason: id);

      final wordEns =
          words.map((w) => (w['en'] as String).toLowerCase()).toSet();
      for (final g in groups) {
        final ess = g['essential'] as Map<String, dynamic>;
        final en = ess['en'] as String;
        expect(wordEns.contains(en.toLowerCase()), isTrue, reason: en);
        expect(en.contains(' '), isTrue, reason: 'idiom should be multi-word: $en');

        final cloze = WordClozeData.fromJson(
          (g['cloze'] as Map).cast<String, dynamic>(),
        );
        expect(cloze.sentence.contains('_____'), isTrue, reason: en);
        expect(cloze.blankForm, en);
        expect(cloze.exampleKo.trim().isNotEmpty, isTrue, reason: en);
        expect(cloze.agreement.wordClass, 'adjective');
        expect(cloze.agreement.usage, 'participle');

        final filled = cloze.sentence.replaceFirst('_____', cloze.blankForm);
        final main = g['mainExample'] as String;
        expect(
          filled.toLowerCase(),
          main.toLowerCase(),
          reason: '$id: $en\nfilled=$filled\nmain=$main',
        );
      }
    }
  });

  test('Hub sort: passive after preposition, before prefix', () {
    final prep = WordTheme(
      id: WordProblemGuidelines.prepositionPlaceThemeId,
      nameKo: '전치사 1',
      nameEn: 'Prep',
      gradeBand: GradeBand.middle,
      words: const [],
      themePos: 'preposition',
    );
    final passive = WordTheme(
      id: WordProblemGuidelines.passiveWithThemeId,
      nameKo: '수동 숙어 1',
      nameEn: 'Passive',
      gradeBand: GradeBand.middle,
      words: const [],
      themePos: 'phrase',
    );
    final prefix = WordTheme(
      id: WordProblemGuidelines.rePrefixThemeId,
      nameKo: '접두 re',
      nameEn: 're-',
      gradeBand: GradeBand.middle,
      words: const [],
    );
    expect(WordTheme.compareMiddle(prep, passive), lessThan(0));
    expect(WordTheme.compareMiddle(passive, prefix), lessThan(0));
  });
}
